import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../models/music_metadata.dart';

/// Metadata musical aberto do MusicBrainz. Não fornece letras nem cifras.
/// O serviço serializa pedidos para respeitar o limite público de requisições.
abstract final class MusicBrainzService {
  static final HttpClient _http = HttpClient()
    ..connectionTimeout = const Duration(seconds: 12);
  static Future<void> _requestQueue = Future<void>.value();
  static DateTime? _lastRequestAt;
  static final Map<String, List<MusicArtist>> _artistCache = {};
  static final Map<String, List<MusicRecording>> _recordingCache = {};
  static final Map<String, List<MusicRecording>> _artistRecordingCache = {};
  static final Map<String, List<MusicRecording>> _releaseGroupRecordingCache = {};
  static final Map<String, List<MusicReleaseGroup>> _releaseGroupCache = {};

  static const _userAgent =
      'CifraX/0.8.0 (https://github.com/natanaelmarcolino123-rgb/cifrax2)';

  static Future<List<MusicArtist>> searchArtists(String query) async {
    final term = query.trim();
    if (term.length < 2) return <MusicArtist>[];
    final cacheKey = term.toLowerCase();
    final cached = _artistCache[cacheKey];
    if (cached != null) return cached;

    final json = await _getJson(
      '/ws/2/artist/',
      <String, String>{
        'query': 'artist:' + term,
        'fmt': 'json',
        'limit': '15',
      },
    );
    final rows = json['artists'];
    final results = rows is List
        ? rows
            .whereType<Map>()
            .map((row) => MusicArtist.fromJson(Map<String, dynamic>.from(row)))
            .where((artist) => artist.id.isNotEmpty && artist.name.isNotEmpty)
            .toList(growable: false)
        : <MusicArtist>[];
    _remember(_artistCache, cacheKey, results);
    return results;
  }

  static Future<List<MusicRecording>> searchRecordings(String query) async {
    final term = query.trim();
    if (term.length < 2) return <MusicRecording>[];
    final cacheKey = term.toLowerCase();
    final cached = _recordingCache[cacheKey];
    if (cached != null) return cached;

    final json = await _getJson(
      '/ws/2/recording/',
      <String, String>{
        'query': term,
        'fmt': 'json',
        'limit': '20',
        'inc': 'artist-credits+releases',
      },
    );
    final rows = json['recordings'];
    final results = rows is List
        ? rows
            .whereType<Map>()
            .map((row) =>
                MusicRecording.fromJson(Map<String, dynamic>.from(row)))
            .where((recording) =>
                recording.id.isNotEmpty && recording.title.isNotEmpty)
            .toList(growable: false)
        : <MusicRecording>[];
    _remember(_recordingCache, cacheKey, results);
    return results;
  }

  /// Gravações ligadas ao artista. A pesquisa MusicBrainz permite paginação
  /// com até 100 resultados por pedido.
  static Future<List<MusicRecording>> recordingsForArtist(
    String artistId, {
    int offset = 0,
    int limit = 100,
  }) async {
    final id = artistId.trim();
    if (id.isEmpty) return <MusicRecording>[];
    final safeOffset = offset < 0 ? 0 : offset;
    final safeLimit = limit.clamp(1, 100);
    final cacheKey = '$id:$safeOffset:$safeLimit';
    final cached = _artistRecordingCache[cacheKey];
    if (cached != null) return cached;

    final json = await _getJson(
      '/ws/2/recording/',
      <String, String>{
        'query': 'arid:$id',
        'fmt': 'json',
        'limit': safeLimit.toString(),
        'offset': safeOffset.toString(),
        'inc': 'artist-credits+releases',
      },
    );
    final rows = json['recordings'];
    final results = rows is List
        ? rows
            .whereType<Map>()
            .map((row) =>
                MusicRecording.fromJson(Map<String, dynamic>.from(row)))
            .where((recording) =>
                recording.id.isNotEmpty && recording.title.isNotEmpty)
            .toList(growable: false)
        : <MusicRecording>[];
    _remember(_artistRecordingCache, cacheKey, results);
    return results;
  }

  /// Álbuns, EPs e singles publicados associados ao artista.
  static Future<List<MusicReleaseGroup>> releaseGroupsForArtist(
    String artistId, {
    int offset = 0,
    int limit = 100,
  }) async {
    final id = artistId.trim();
    if (id.isEmpty) return <MusicReleaseGroup>[];
    final safeOffset = offset < 0 ? 0 : offset;
    final safeLimit = limit.clamp(1, 100);
    final cacheKey = '$id:$safeOffset:$safeLimit';
    final cached = _releaseGroupCache[cacheKey];
    if (cached != null) return cached;

    final json = await _getJson(
      '/ws/2/release-group/',
      <String, String>{
        'query': 'arid:$id',
        'fmt': 'json',
        'limit': safeLimit.toString(),
        'offset': safeOffset.toString(),
      },
    );
    final rows = json['release-groups'];
    final results = rows is List
        ? rows
            .whereType<Map>()
            .map((row) =>
                MusicReleaseGroup.fromJson(Map<String, dynamic>.from(row)))
            .where((release) =>
                release.id.isNotEmpty && release.title.isNotEmpty)
            .toList(growable: false)
        : <MusicReleaseGroup>[];
    _remember(_releaseGroupCache, cacheKey, results);
    return results;
  }

  /// Faixas associadas a um álbum, EP ou single específico.
  static Future<List<MusicRecording>> recordingsForReleaseGroup(
    String releaseGroupId, {
    int offset = 0,
    int limit = 100,
  }) async {
    final id = releaseGroupId.trim();
    if (id.isEmpty) return <MusicRecording>[];
    final safeOffset = offset < 0 ? 0 : offset;
    final safeLimit = limit.clamp(1, 100);
    final cacheKey = '$id:$safeOffset:$safeLimit';
    final cached = _releaseGroupRecordingCache[cacheKey];
    if (cached != null) return cached;

    final json = await _getJson(
      '/ws/2/recording/',
      <String, String>{
        'query': 'rgid:$id',
        'fmt': 'json',
        'limit': safeLimit.toString(),
        'offset': safeOffset.toString(),
        'inc': 'artist-credits+releases',
      },
    );
    final rows = json['recordings'];
    final results = rows is List
        ? rows
            .whereType<Map>()
            .map((row) =>
                MusicRecording.fromJson(Map<String, dynamic>.from(row)))
            .where((recording) =>
                recording.id.isNotEmpty && recording.title.isNotEmpty)
            .toList(growable: false)
        : <MusicRecording>[];
    _remember(_releaseGroupRecordingCache, cacheKey, results);
    return results;
  }

  static void _remember<T>(
    Map<String, List<T>> cache,
    String key,
    List<T> value,
  ) {
    if (cache.length >= 60) cache.remove(cache.keys.first);
    cache[key] = value;
  }

  static Future<Map<String, dynamic>> _getJson(
    String path,
    Map<String, String> query,
  ) {
    final completer = Completer<Map<String, dynamic>>();
    _requestQueue = _requestQueue.then((_) async {
      try {
        final previous = _lastRequestAt;
        if (previous != null) {
          final elapsed = DateTime.now().difference(previous);
          const minimumGap = Duration(milliseconds: 1100);
          if (elapsed < minimumGap) {
            await Future<void>.delayed(minimumGap - elapsed);
          }
        }

        final uri = Uri.https('musicbrainz.org', path, query);
        final request = await _http.getUrl(uri);
        request.headers.set(HttpHeaders.userAgentHeader, _userAgent);
        request.headers.set(HttpHeaders.acceptHeader, 'application/json');
        final response =
            await request.close().timeout(const Duration(seconds: 15));
        _lastRequestAt = DateTime.now();

        if (response.statusCode != HttpStatus.ok) {
          throw HttpException(
            'MusicBrainz respondeu com HTTP ' + response.statusCode.toString(),
            uri: uri,
          );
        }

        final body = await response.transform(utf8.decoder).join();
        final decoded = jsonDecode(body);
        if (decoded is! Map) {
          throw const FormatException('Resposta de catálogo inválida.');
        }
        completer.complete(Map<String, dynamic>.from(decoded));
      } catch (error, stackTrace) {
        _lastRequestAt = DateTime.now();
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }
}
