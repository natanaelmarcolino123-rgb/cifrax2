import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/music_metadata.dart';
import '../models/song.dart';
import '../services/musicbrainz_service.dart';
import '../services/online_catalog_service.dart';

class ArtistDetailScreen extends StatefulWidget {
  const ArtistDetailScreen({
    super.key,
    required this.artist,
    required this.catalogSongs,
    required this.onOnlineResults,
  });

  final MusicArtist artist;
  final List<Song> catalogSongs;
  final ValueChanged<List<Song>> onOnlineResults;

  @override
  State<ArtistDetailScreen> createState() => _ArtistDetailScreenState();
}

class _ArtistDetailScreenState extends State<ArtistDetailScreen> {
  static const int _pageSize = 100;

  List<MusicRecording> _recordings = <MusicRecording>[];
  List<MusicReleaseGroup> _albums = <MusicReleaseGroup>[];
  final Set<String> _openingRecordingIds = <String>{};
  bool _loading = true;
  bool _loadingMoreRecordings = false;
  bool _loadingMoreAlbums = false;
  bool _hasMoreRecordings = false;
  bool _hasMoreAlbums = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_loadCatalog());
  }

  Future<void> _loadCatalog() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final recordings = await MusicBrainzService.recordingsForArtist(
        widget.artist.id,
        limit: _pageSize,
      );
      final albums = await MusicBrainzService.releaseGroupsForArtist(
        widget.artist.id,
        limit: _pageSize,
      );
      if (!mounted) return;
      setState(() {
        _recordings = recordings;
        _albums = albums;
        _hasMoreRecordings = recordings.length == _pageSize;
        _hasMoreAlbums = albums.length == _pageSize;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Não foi possível carregar a discografia. Verifique a conexão e tente novamente.';
      });
    }
  }

  String _normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp('[áàãâä]'), 'a')
        .replaceAll(RegExp('[éèêë]'), 'e')
        .replaceAll(RegExp('[íìîï]'), 'i')
        .replaceAll(RegExp('[óòõôö]'), 'o')
        .replaceAll(RegExp('[úùûü]'), 'u')
        .replaceAll('ç', 'c')
        .trim();
  }

  bool _belongsToArtist(String creditedArtists) {
    final artistName = _normalize(widget.artist.name);
    return artistName.isNotEmpty &&
        _normalize(creditedArtists).contains(artistName);
  }

  Song? _findAvailableChord(MusicRecording recording) {
    for (final song in widget.catalogSongs) {
      if (!song.hasChordSheet || song.content.trim().isEmpty) continue;
      if (_normalize(song.title) != _normalize(recording.title)) continue;
      if (_belongsToArtist(song.artist) ||
          _normalize(song.artist) == _normalize(widget.artist.name)) {
        return song;
      }
    }
    return null;
  }

  Future<void> _openRecording(MusicRecording recording) async {
    if (_openingRecordingIds.contains(recording.id)) return;
    setState(() => _openingRecordingIds.add(recording.id));

    Song? selectedSong = _findAvailableChord(recording);
    if (selectedSong == null) {
      try {
        final onlineResults =
            await OnlineCatalogService.searchSongs(recording.title);
        widget.onOnlineResults(onlineResults);
        for (final candidate in onlineResults) {
          if (!candidate.hasChordSheet || candidate.content.trim().isEmpty) {
            continue;
          }
          if (_normalize(candidate.title) != _normalize(recording.title)) {
            continue;
          }
          if (_belongsToArtist(candidate.artist) ||
              _normalize(candidate.artist) == _normalize(widget.artist.name)) {
            selectedSong = candidate;
            break;
          }
        }
      } catch (_) {
        // A discografia continua acessível mesmo quando o catálogo CifraX falha.
      }
    }

    if (!mounted) return;
    setState(() => _openingRecordingIds.remove(recording.id));
    final song = selectedSong ??
        Song(
          id: 'musicbrainz-${recording.id}',
          title: recording.title,
          artist: recording.artist.isEmpty
              ? widget.artist.name
              : recording.artist,
          key: 'C',
          content: '',
          isOnline: true,
          hasChordSheet: false,
        );
    Navigator.pushNamed(context, '/song', arguments: song);
  }

  Future<void> _loadMoreRecordings() async {
    if (_loadingMoreRecordings || !_hasMoreRecordings) return;
    setState(() => _loadingMoreRecordings = true);
    try {
      final page = await MusicBrainzService.recordingsForArtist(
        widget.artist.id,
        offset: _recordings.length,
        limit: _pageSize,
      );
      if (!mounted) return;
      setState(() {
        _recordings = <MusicRecording>[..._recordings, ...page];
        _hasMoreRecordings = page.length == _pageSize;
        _loadingMoreRecordings = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingMoreRecordings = false);
      _showMessage('Não foi possível carregar mais faixas.');
    }
  }

  Future<void> _loadMoreAlbums() async {
    if (_loadingMoreAlbums || !_hasMoreAlbums) return;
    setState(() => _loadingMoreAlbums = true);
    try {
      final page = await MusicBrainzService.releaseGroupsForArtist(
        widget.artist.id,
        offset: _albums.length,
        limit: _pageSize,
      );
      if (!mounted) return;
      setState(() {
        _albums = <MusicReleaseGroup>[..._albums, ...page];
        _hasMoreAlbums = page.length == _pageSize;
        _loadingMoreAlbums = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingMoreAlbums = false);
      _showMessage('Não foi possível carregar mais lançamentos.');
    }
  }

  Future<void> _openAlbum(MusicReleaseGroup album) async {
    final tracksFuture = MusicBrainzService.recordingsForReleaseGroup(album.id);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) => SizedBox(
        height: MediaQuery.of(sheetContext).size.height * 0.72,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
          child: FutureBuilder<List<MusicRecording>>(
            future: tracksFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return const Center(
                  child: Text('Não foi possível carregar as faixas deste lançamento.'),
                );
              }
              final tracks = snapshot.data ?? <MusicRecording>[];
              if (tracks.isEmpty) {
                return const Center(
                  child: Text('Nenhuma faixa cadastrada para este lançamento.'),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
                    child: Text(
                      album.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: tracks.length,
                      itemBuilder: (context, index) {
                        final track = tracks[index];
                        return ListTile(
                          leading: const Icon(Icons.music_note_rounded),
                          title: Text(track.title),
                          subtitle: Text(
                            track.artist.isEmpty
                                ? widget.artist.name
                                : track.artist,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onTap: () {
                            Navigator.pop(sheetContext);
                            unawaited(_openRecording(track));
                          },
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _openArtistSource() async {
    try {
      await launchUrl(
        widget.artist.sourceUri,
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      if (mounted) _showMessage('Não foi possível abrir a fonte.');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _loadingState() =>
      const Center(child: CircularProgressIndicator());

  Widget _errorState() => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_rounded, size: 42),
              const SizedBox(height: 12),
              Text(
                _error ?? 'O catálogo não respondeu.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _loadCatalog,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );

  Widget _loadMoreButton({
    required bool loading,
    required VoidCallback onPressed,
    required String label,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 88),
      child: Center(
        child: OutlinedButton.icon(
          onPressed: loading ? null : onPressed,
          icon: loading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.expand_more_rounded),
          label: Text(loading ? 'Carregando' : label),
        ),
      ),
    );
  }

  Widget _buildRecordings() {
    if (_loading) return _loadingState();
    if (_error != null && _recordings.isEmpty) return _errorState();
    if (_recordings.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(28),
          child: Text(
            'Nenhuma gravação foi encontrada para este artista.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _loadCatalog,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 8, bottom: 24),
        itemCount: _recordings.length + (_hasMoreRecordings ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _recordings.length) {
            return _loadMoreButton(
              loading: _loadingMoreRecordings,
              onPressed: _loadMoreRecordings,
              label: 'Carregar mais faixas',
            );
          }
          final recording = _recordings[index];
          final available = _findAvailableChord(recording) != null;
          final opening = _openingRecordingIds.contains(recording.id);
          final details = <String>[
            if (recording.artist.isNotEmpty) recording.artist,
            if (recording.releaseDate.isNotEmpty) recording.releaseDate,
            available ? 'Cifra disponível no CifraX' : 'Cifra ainda não cadastrada',
          ];
          return ListTile(
            key: ValueKey<String>('artist-recording-${recording.id}'),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 3,
            ),
            leading: CircleAvatar(
              backgroundColor: const Color(0x223ED6E8),
              child: Icon(
                available ? Icons.library_music_rounded : Icons.music_note_rounded,
                color: const Color(0xFF55D6E8),
              ),
            ),
            title: Text(
              recording.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              details.join(' • '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: opening
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.chevron_right_rounded),
            onTap: () => _openRecording(recording),
          );
        },
      ),
    );
  }

  Widget _buildAlbums() {
    if (_loading) return _loadingState();
    if (_error != null && _albums.isEmpty) return _errorState();
    if (_albums.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(28),
          child: Text(
            'Nenhum álbum, EP ou single foi encontrado para este artista.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _loadCatalog,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 8, bottom: 24),
        itemCount: _albums.length + (_hasMoreAlbums ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _albums.length) {
            return _loadMoreButton(
              loading: _loadingMoreAlbums,
              onPressed: _loadMoreAlbums,
              label: 'Carregar mais lançamentos',
            );
          }
          final album = _albums[index];
          final details = <String>[
            if (album.primaryType.isNotEmpty) album.primaryType,
            ...album.secondaryTypes,
            if (album.firstReleaseDate.isNotEmpty) album.firstReleaseDate,
          ];
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 3,
            ),
            leading: const CircleAvatar(
              backgroundColor: Color(0x22A78BFA),
              child: Icon(Icons.album_rounded, color: Color(0xFFA78BFA)),
            ),
            title: Text(
              album.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              details.isEmpty ? 'Lançamento • MusicBrainz' : details.join(' • '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => _openAlbum(album),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final detailParts = <String>[
      if (widget.artist.type.isNotEmpty) widget.artist.type,
      if (widget.artist.country.isNotEmpty) widget.artist.country,
      if (widget.artist.disambiguation.isNotEmpty)
        widget.artist.disambiguation,
    ];

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.artist.name),
          actions: [
            IconButton(
              tooltip: 'Abrir fonte do artista',
              onPressed: _openArtistSource,
              icon: const Icon(Icons.open_in_new_rounded),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Músicas'),
              Tab(text: 'Álbuns'),
            ],
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 24,
                    backgroundColor: Color(0x223ED6E8),
                    child: Icon(
                      Icons.person_rounded,
                      color: Color(0xFF55D6E8),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      detailParts.isEmpty
                          ? 'Discografia e gravações • MusicBrainz'
                          : detailParts.join(' • '),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(18, 0, 18, 8),
              child: Text(
                'Títulos, gravações e lançamentos são metadados musicais. As cifras só abrem quando há uma versão autorizada cadastrada no CifraX.',
                style: TextStyle(
                  color: Colors.white38,
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildRecordings(),
                  _buildAlbums(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
