import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/cloud_library.dart';
import '../models/repertoire.dart';
import '../models/song.dart';
import 'supabase_service.dart';

/// Busca o catálogo público e sincroniza a biblioteca da conta autenticada.
/// O catálogo só devolve cifras que passaram pela política de publicação e
/// autorização do banco.
abstract final class OnlineCatalogService {
  static SupabaseClient? get _client => SupabaseService.client;

  static bool get isAvailable => _client != null;

  static const _songSelection =
      'id,title,artist_id,artists!inner(name),chord_sheets(title,key_name,content,capo)';

  static Future<List<Song>> searchSongs(String query) async {
    final client = _client;
    if (client == null) return <Song>[];

    final term = query.trim().replaceAll('%', '').replaceAll(',', '');
    if (term.length < 2) return <Song>[];

    final pattern = '%$term%';
    final titleRows = await client
        .from('songs')
        .select(_songSelection)
        .eq('is_published', true)
        .eq('artists.is_published', true)
        .ilike('title', pattern)
        .limit(25);

    final artistRows = await client
        .from('artists')
        .select('id')
        .eq('is_published', true)
        .ilike('name', pattern)
        .limit(10);

    final artistIds = artistRows
        .map((row) => row['id'])
        .whereType<String>()
        .toList(growable: false);

    List<dynamic> artistSongRows = <dynamic>[];
    if (artistIds.isNotEmpty) {
      artistSongRows = await client
          .from('songs')
          .select(_songSelection)
          .eq('is_published', true)
          .eq('artists.is_published', true)
          .inFilter('artist_id', artistIds)
          .limit(25);
    }

    final uniqueRows = <String, Map<String, dynamic>>{};
    for (final row in [...titleRows, ...artistSongRows]) {
      if (row is Map) {
        final item = Map<String, dynamic>.from(row);
        final id = item['id'];
        if (id is String) uniqueRows[id] = item;
      }
    }

    return uniqueRows.values.map(_songFromRow).toList(growable: false);
  }

  static Song _songFromRow(Map<String, dynamic> row) {
    final artistValue = row['artists'];
    Map<String, dynamic>? artist;
    if (artistValue is Map) {
      artist = Map<String, dynamic>.from(artistValue);
    } else if (artistValue is List &&
        artistValue.isNotEmpty &&
        artistValue.first is Map) {
      artist = Map<String, dynamic>.from(artistValue.first as Map);
    }

    final sheetsValue = row['chord_sheets'];
    final sheets = sheetsValue is List
        ? sheetsValue.whereType<Map>().map(
              (item) => Map<String, dynamic>.from(item),
            )
        : const <Map<String, dynamic>>[];
    final Map<String, dynamic>? availableSheet =
        sheets.cast<Map<String, dynamic>?>().firstWhere(
              (sheet) =>
                  sheet != null &&
                  sheet['content'] is String &&
                  (sheet['content'] as String).trim().isNotEmpty,
              orElse: () => null,
            );

    final id = row['id'] is String ? row['id'] as String : '';
    final title =
        row['title'] is String ? row['title'] as String : 'Sem título';
    final artistName =
        artist?['name'] is String ? artist!['name'] as String : 'Artista';
    final content = availableSheet?['content'] is String
        ? availableSheet!['content'] as String
        : '';
    final key = availableSheet?['key_name'] is String
        ? availableSheet!['key_name'] as String
        : 'C';

    return Song(
      id: id,
      title: title,
      artist: artistName,
      key: key,
      content: content,
      isOnline: true,
      hasChordSheet: content.trim().isNotEmpty,
    );
  }

  /// Pesquisa apenas os hinos publicados sob o registro Harpa Cristã.
  /// Letras e cifras continuam sujeitas às mesmas regras de autorização do catálogo.
  static Future<List<Song>> searchHymns(String query) async {
    final client = _client;
    if (client == null) return <Song>[];

    final term = query.trim().replaceAll('%', '').replaceAll(',', '');
    final artistRows = await client
        .from('artists')
        .select('id')
        .ilike('name', 'Harpa Cristã')
        .eq('is_published', true)
        .limit(1);
    if (artistRows.isEmpty || artistRows.first['id'] is! String) {
      return <Song>[];
    }

    final artistId = artistRows.first['id'] as String;
    final List<dynamic> rows;
    if (term.isEmpty) {
      rows = await client
          .from('songs')
          .select(_songSelection)
          .eq('artist_id', artistId)
          .eq('is_published', true)
          .eq('artists.is_published', true)
          .order('title')
          .limit(100);
    } else {
      rows = await client
          .from('songs')
          .select(_songSelection)
          .eq('artist_id', artistId)
          .eq('is_published', true)
          .eq('artists.is_published', true)
          .ilike('title', '%$term%')
          .order('title')
          .limit(100);
    }

    return rows
        .whereType<Map>()
        .map((row) => _songFromRow(Map<String, dynamic>.from(row)))
        .toList(growable: false);
  }

  static Future<CloudLibrary> syncLibrary({
    required List<Song> allSongs,
    required List<Song> customSongs,
    required Set<String> favoriteIds,
    required List<Repertoire> repertoires,
  }) async {
    final client = _client;
    final userId = client?.auth.currentUser?.id;
    if (client == null || userId == null) {
      throw StateError('Entre na sua conta antes de sincronizar.');
    }

    final customRows = customSongs
        .map((song) => <String, dynamic>{
              'user_id': userId,
              'client_id': song.id,
              'title': song.title,
              'artist_name': song.artist,
              'key_name': song.key,
              'capo': 0,
              'content': song.content,
            })
        .toList(growable: false);
    if (customRows.isNotEmpty) {
      await client.from('user_custom_songs').upsert(
            customRows,
            onConflict: 'user_id,client_id',
          );
    }

    final repertoireRows = repertoires
        .map((item) => <String, dynamic>{
              'user_id': userId,
              'client_id': item.id,
              'name': item.name,
            })
        .toList(growable: false);

    final remoteRepertoires = repertoireRows.isEmpty
        ? <dynamic>[]
        : await client
            .from('user_repertoires')
            .upsert(repertoireRows, onConflict: 'user_id,client_id')
            .select('id,client_id');

    final remoteIdByClientId = <String, String>{
      for (final row in remoteRepertoires)
        if (row['client_id'] is String && row['id'] is String)
          row['client_id'] as String: row['id'] as String,
    };

    final onlineSongIds = allSongs
        .where((song) => song.isOnline && _isUuid(song.id))
        .map((song) => song.id)
        .toSet();

    final favoriteRows = favoriteIds
        .where(onlineSongIds.contains)
        .map((songId) => <String, dynamic>{
              'user_id': userId,
              'song_id': songId,
            })
        .toList(growable: false);
    if (favoriteRows.isNotEmpty) {
      await client.from('user_favorites').upsert(
            favoriteRows,
            onConflict: 'user_id,song_id',
          );
    }

    final membershipRows = <Map<String, dynamic>>[];
    for (final repertoire in repertoires) {
      final remoteRepertoireId = remoteIdByClientId[repertoire.id];
      if (remoteRepertoireId == null) continue;
      for (final songId in repertoire.songIds) {
        if (!onlineSongIds.contains(songId)) continue;
        membershipRows.add({
          'repertoire_id': remoteRepertoireId,
          'song_id': songId,
        });
      }
    }
    if (membershipRows.isNotEmpty) {
      await client.from('user_repertoire_songs').upsert(
            membershipRows,
            onConflict: 'repertoire_id,song_id',
          );
    }

    final remoteCustomRows = await client.from('user_custom_songs').select();
    final remoteFavoriteRows =
        await client.from('user_favorites').select('song_id');
    final remoteRepertoireRows =
        await client.from('user_repertoires').select('id,client_id,name');
    final remoteMembershipRows = await client
        .from('user_repertoire_songs')
        .select('repertoire_id,song_id');

    final mergedCustoms = <String, Song>{
      for (final song in customSongs) song.id: song,
    };
    for (final row in remoteCustomRows) {
      final clientId = row['client_id'] is String
          ? row['client_id'] as String
          : row['id'].toString();
      mergedCustoms[clientId] = Song(
        id: clientId,
        title: row['title'] as String? ?? 'Sem título',
        artist: row['artist_name'] as String? ?? 'Minha cifra',
        key: row['key_name'] as String? ?? 'C',
        content: row['content'] as String? ?? '',
        isCustom: true,
      );
    }

    final mergedFavorites = <String>{
      ...favoriteIds,
      for (final row in remoteFavoriteRows)
        if (row['song_id'] is String) row['song_id'] as String,
    };

    final membershipsByRemoteId = <String, Set<String>>{};
    for (final row in remoteMembershipRows) {
      final repertoireId = row['repertoire_id'];
      final songId = row['song_id'];
      if (repertoireId is String && songId is String) {
        membershipsByRemoteId
            .putIfAbsent(repertoireId, () => <String>{})
            .add(songId);
      }
    }

    final mergedRepertoires = <String, Repertoire>{
      for (final item in repertoires) item.id: item,
    };
    final remoteSongIds = <String>{};
    for (final row in remoteRepertoireRows) {
      final clientId = row['client_id'] is String
          ? row['client_id'] as String
          : row['id'].toString();
      final remoteId = row['id'].toString();
      final remoteSongs = membershipsByRemoteId[remoteId] ?? <String>{};
      remoteSongIds.addAll(remoteSongs);
      final existing = mergedRepertoires[clientId];
      mergedRepertoires[clientId] = Repertoire(
        id: clientId,
        name: row['name'] as String? ?? existing?.name ?? 'Repertório',
        songIds: <String>{
          ...?existing?.songIds,
          ...remoteSongs,
        }.toList(),
      );
    }

    final idsToFetch = <String>{
      ...remoteSongIds,
      ...mergedFavorites.where(_isUuid),
    };
    final onlineSongs = await _fetchSongsByIds(client, idsToFetch);

    return CloudLibrary(
      customSongs: mergedCustoms.values.toList(growable: false),
      onlineSongs: onlineSongs,
      favoriteIds: mergedFavorites,
      repertoires: mergedRepertoires.values.toList(growable: false),
    );
  }

  static Future<List<Song>> _fetchSongsByIds(
    SupabaseClient client,
    Set<String> ids,
  ) async {
    if (ids.isEmpty) return <Song>[];
    final rows = await client
        .from('songs')
        .select(_songSelection)
        .eq('is_published', true)
        .inFilter('id', ids.toList(growable: false))
        .limit(100);
    return rows
        .whereType<Map>()
        .map((row) => _songFromRow(Map<String, dynamic>.from(row)))
        .toList(growable: false);
  }

  static bool _isUuid(String value) {
    return RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-8][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
    ).hasMatch(value);
  }
}
