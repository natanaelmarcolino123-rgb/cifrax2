import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/music_metadata.dart';
import 'artist_detail_screen.dart';
import '../models/song.dart';
import '../services/musicbrainz_service.dart';
import '../services/online_catalog_service.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.songs,
    required this.isFavorite,
    required this.onFavoriteChanged,
    required this.onCreateSong,
    required this.onEditSong,
    required this.onDeleteSong,
    required this.onOnlineResults,
  });

  final List<Song> songs;
  final bool Function(String id) isFavorite;
  final ValueChanged<Song> onFavoriteChanged;
  final VoidCallback onCreateSong;
  final ValueChanged<Song> onEditSong;
  final ValueChanged<Song> onDeleteSong;
  final ValueChanged<List<Song>> onOnlineResults;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';
  int _category = 0;
  Timer? _debounce;
  List<Song> _onlineResults = <Song>[];
  List<Song> _hymnResults = <Song>[];
  List<MusicArtist> _artistResults = <MusicArtist>[];
  List<MusicRecording> _recordingResults = <MusicRecording>[];
  bool _onlineLoading = false;
  bool _onlineSearched = false;
  String? _onlineError;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  String _normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp('[áàãâä]'), 'a')
        .replaceAll(RegExp('[éèêë]'), 'e')
        .replaceAll(RegExp('[íìîï]'), 'i')
        .replaceAll(RegExp('[óòõôö]'), 'o')
        .replaceAll(RegExp('[úùûü]'), 'u')
        .replaceAll('ç', 'c');
  }

  String get _searchHint {
    switch (_category) {
      case 1:
        return 'Nome do artista ou banda';
      case 2:
        return 'Número ou título do hino';
      default:
        return 'Música ou artista';
    }
  }

  void _clearRemoteResults() {
    _onlineResults = <Song>[];
    _hymnResults = <Song>[];
    _artistResults = <MusicArtist>[];
    _recordingResults = <MusicRecording>[];
    _onlineSearched = false;
    _onlineError = null;
  }

  void _selectCategory(int value) {
    if (_category == value) return;
    setState(() {
      _category = value;
      _clearRemoteResults();
      _onlineLoading = false;
    });
    _debounce?.cancel();
    if (_query.trim().length >= 2) {
      setState(() => _onlineLoading = true);
      _debounce = Timer(const Duration(milliseconds: 650), _searchOnline);
    }
  }

  void _queryChanged(String value) {
    setState(() {
      _query = value;
      _clearRemoteResults();
    });
    _debounce?.cancel();

    if (value.trim().length < 2) {
      setState(() => _onlineLoading = false);
      return;
    }

    setState(() => _onlineLoading = true);
    _debounce = Timer(const Duration(milliseconds: 650), _searchOnline);
  }

  Future<void> _searchOnline() async {
    final query = _query.trim();
    final category = _category;
    if (query.length < 2) return;

    try {
      if (category == 1) {
        final artists = await MusicBrainzService.searchArtists(query);
        if (!mounted || query != _query.trim() || category != _category) return;
        setState(() {
          _artistResults = artists;
          _onlineLoading = false;
          _onlineSearched = true;
          _onlineError = null;
        });
        return;
      }

      if (category == 2) {
        final hymns = await OnlineCatalogService.searchHymns(query);
        if (!mounted || query != _query.trim() || category != _category) return;
        setState(() {
          _hymnResults = hymns;
          _onlineLoading = false;
          _onlineSearched = true;
          _onlineError = null;
        });
        widget.onOnlineResults(hymns);
        return;
      }

      final songs = await OnlineCatalogService.searchSongs(query);
      List<MusicRecording> recordings = <MusicRecording>[];
      try {
        recordings = await MusicBrainzService.searchRecordings(query);
      } catch (_) {
        // A busca no catálogo CifraX continua disponível se o provedor externo falhar.
      }
      if (!mounted || query != _query.trim() || category != _category) return;
      setState(() {
        _onlineResults = songs;
        _recordingResults = recordings;
        _onlineLoading = false;
        _onlineSearched = true;
        _onlineError = null;
      });
      widget.onOnlineResults(songs);
    } catch (_) {
      if (!mounted || query != _query.trim() || category != _category) return;
      setState(() {
        _onlineLoading = false;
        _onlineSearched = true;
        _onlineError = 'Não foi possível pesquisar agora. Confira a conexão.';
      });
    }
  }

  Future<void> _openSource(Uri uri) async {
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não foi possível abrir a fonte.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não foi possível abrir a fonte.')),
        );
      }
    }
  }

  Future<void> _confirmDelete(Song song) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Excluir cifra?'),
        content: Text('“' + song.title + '” será removida deste aparelho.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmed == true) widget.onDeleteSong(song);
  }

  Future<void> _showSongActions(Song song) async {
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.music_note_rounded),
              title: Text(song.title),
              subtitle: Text(song.artist),
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Editar'),
              onTap: () {
                Navigator.pop(sheetContext);
                widget.onEditSong(song);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded),
              title: const Text('Excluir'),
              onTap: () {
                Navigator.pop(sheetContext);
                unawaited(_confirmDelete(song));
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _songTile(Song song) {
    final isFavorite = widget.isFavorite(song.id);
    final subtitle = song.artist + ' • Tom ' + song.key +
        (song.isCustom ? ' • Minha cifra' : '') +
        (song.isOnline ? ' • Online' : '') +
        (song.isOnline && !song.hasChordSheet ? ' • Sem cifra' : '');
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 18, vertical: 3),
          leading: CircleAvatar(
            backgroundColor: const Color(0x22A78BFA),
            child: Icon(
              song.isCustom
                  ? Icons.edit_note_rounded
                  : song.isOnline
                      ? Icons.cloud_done_rounded
                      : Icons.music_note_rounded,
              color: const Color(0xFFA78BFA),
            ),
          ),
          title: Text(
            song.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (song.isCustom)
                IconButton(
                  tooltip: 'Ações da cifra',
                  icon: const Icon(Icons.more_vert_rounded),
                  onPressed: () => _showSongActions(song),
                ),
              IconButton(
                tooltip: isFavorite
                    ? 'Remover dos favoritos'
                    : 'Adicionar aos favoritos',
                icon: Icon(
                  isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isFavorite ? const Color(0xFFFF7B9C) : null,
                ),
                onPressed: () => widget.onFavoriteChanged(song),
              ),
            ],
          ),
          onTap: () =>
              Navigator.pushNamed(context, '/song', arguments: song),
        ),
        const Divider(
          height: 1,
          thickness: 0.5,
          indent: 72,
          endIndent: 16,
          color: Color(0x223E4057),
        ),
      ],
    );
  }

  Widget _artistTile(MusicArtist artist) {
    final parts = <String>[
      if (artist.type.isNotEmpty) artist.type,
      if (artist.country.isNotEmpty) artist.country,
      if (artist.disambiguation.isNotEmpty) artist.disambiguation,
    ];
    final details = parts.isEmpty ? 'Artista • MusicBrainz' : parts.join(' • ');
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 3),
      leading: const CircleAvatar(
        backgroundColor: Color(0x223ED6E8),
        child: Icon(Icons.person_rounded, color: Color(0xFF55D6E8)),
      ),
      title: Text(
        artist.name,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(details),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => ArtistDetailScreen(
            artist: artist,
            catalogSongs: widget.songs,
            onOnlineResults: widget.onOnlineResults,
          ),
        ),
      ),
    );
  }

  Widget _recordingTile(MusicRecording recording) {
    final parts = <String>[
      if (recording.artist.isNotEmpty) recording.artist,
      if (recording.releaseTitle.isNotEmpty) recording.releaseTitle,
      if (recording.releaseDate.isNotEmpty) recording.releaseDate,
    ];
    final details = parts.isEmpty
        ? 'Metadados musicais • MusicBrainz'
        : parts.join(' • ');
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 3),
      leading: const CircleAvatar(
        backgroundColor: Color(0x22A78BFA),
        child: Icon(Icons.album_rounded, color: Color(0xFFA78BFA)),
      ),
      title: Text(recording.title,
          style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(details, maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: IconButton(
        tooltip: 'Abrir no MusicBrainz',
        icon: const Icon(Icons.open_in_new_rounded, size: 18),
        onPressed: () => _openSource(recording.sourceUri),
      ),
      onTap: () => _openSource(Uri.https(
        'www.cifraclub.com.br', '/',
        {'q': '${recording.title} ${recording.artist}'},
      )),
    );
  }

  Widget _harpaIntro() {
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.menu_book_rounded,
                    color: Color(0xFF55D6E8), size: 26),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Harpa Cristã',
                    style: TextStyle(
                        fontSize: 19, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Uma área dedicada aos hinos, com pesquisa por número ou título. '
              'As letras e cifras só serão exibidas quando houver autorização '
              'ou quando forem conteúdo de domínio público devidamente verificado.',
              style: TextStyle(color: Colors.white70, height: 1.45),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _openSource(
                Uri.parse('https://www.harpacrista.com.br/'),
              ),
              icon: const Icon(Icons.open_in_new_rounded),
              label: const Text('Site oficial da Harpa Cristã'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, String count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(19, 12, 19, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Color(0xFF55D6E8),
                fontSize: 10,
                letterSpacing: 1.3,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          Text(count,
              style: const TextStyle(color: Colors.white38, fontSize: 11)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final query = _normalize(_query.trim());
    final filteredLocalResults = _category == 0
        ? widget.songs
            .where((song) =>
                query.isEmpty ||
                _normalize(song.title + ' ' + song.artist).contains(query))
            .toList()
        : <Song>[];
    // Keep personal songs first without reordering the starter catalog.
    final localResults = <Song>[
      ...filteredLocalResults.where((song) => song.isCustom),
      ...filteredLocalResults.where((song) => !song.isCustom),
    ];

    String identity(Song song) =>
        _normalize(song.title.trim() + '|' + song.artist.trim());
    final preferredByIdentity = <String, Song>{};
    for (final song in localResults) {
      final key = identity(song);
      final existing = preferredByIdentity[key];
      if (existing == null || song.isOnline) preferredByIdentity[key] = song;
    }
    for (final song in _onlineResults) {
      preferredByIdentity[identity(song)] = song;
    }
    final visibleLocalResults =
        preferredByIdentity.values.toList(growable: false);
    final visibleIdentities = preferredByIdentity.keys.toSet();
    final remoteOnly = _onlineResults
        .where((song) => !visibleIdentities.contains(identity(song)))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Explorar músicas')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: widget.onCreateSong,
        icon: const Icon(Icons.add_rounded),
        label: Text(_category == 2 ? 'Criar cifra de hino' : 'Criar cifra'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('Músicas'),
                    selected: _category == 0,
                    onSelected: (_) => _selectCategory(0),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Artistas'),
                    selected: _category == 1,
                    onSelected: (_) => _selectCategory(1),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Harpa Cristã'),
                    selected: _category == 2,
                    onSelected: (_) => _selectCategory(2),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: TextField(
              controller: _controller,
              onChanged: _queryChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: _searchHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Limpar busca',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _controller.clear();
                          _queryChanged('');
                        },
                      ),
              ),
            ),
          ),
          if (_onlineLoading) const LinearProgressIndicator(minHeight: 2),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 220, top: 6),
              children: [
                if (_category == 2 && _query.isEmpty) _harpaIntro(),
                if (_category == 0 && localResults.isNotEmpty) ...[
                  _sectionTitle(
                    query.isEmpty ? 'NO SEU APARELHO' : 'RESULTADOS SALVOS',
                    localResults.length.toString(),
                  ),
                  for (final song in visibleLocalResults) _songTile(song),
                ],
                if (_category == 0 && remoteOnly.isNotEmpty) ...[
                  _sectionTitle('CATÁLOGO CIFRAX', remoteOnly.length.toString()),
                  for (final song in remoteOnly) _songTile(song),
                ],
                if (_category == 0 && _recordingResults.isNotEmpty) ...[
                  _sectionTitle('CATÁLOGO MUSICAL • MUSICBRAINZ',
                      _recordingResults.length.toString()),
                  for (final recording in _recordingResults)
                    _recordingTile(recording),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(20, 8, 20, 14),
                    child: Text(
                      'Estes resultados contêm metadados e links de referência, não letras ou cifras.',
                      style: TextStyle(color: Colors.white38, fontSize: 11),
                    ),
                  ),
                ],
                if (_category == 1 && _artistResults.isNotEmpty) ...[
                  _sectionTitle('ARTISTAS • MUSICBRAINZ',
                      _artistResults.length.toString()),
                  for (final artist in _artistResults) _artistTile(artist),
                ],
                if (_category == 2 && _hymnResults.isNotEmpty) ...[
                  _sectionTitle('HINOS DISPONÍVEIS',
                      _hymnResults.length.toString()),
                  for (final hymn in _hymnResults) _songTile(hymn),
                ],
                if (_onlineError != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 14, 24, 10),
                    child: Text(
                      _onlineError!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white60),
                    ),
                  ),
                if (_onlineSearched &&
                    _category == 1 &&
                    _artistResults.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(28),
                    child: Text(
                      'Nenhum artista encontrado. Tente outro nome.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                if (_onlineSearched &&
                    _category == 2 &&
                    _hymnResults.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(28),
                    child: Text(
                      'Ainda não há hinos autorizados com esse número ou título no catálogo CifraX.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                if (_onlineSearched &&
                    _category == 0 &&
                    remoteOnly.isEmpty &&
                    localResults.isEmpty &&
                    _recordingResults.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(28),
                    child: Text(
                      'Nenhuma música encontrada no aparelho ou nos catálogos online.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                if (_query.isEmpty && _category == 0 && localResults.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(28),
                    child: Text(
                      'Suas músicas salvas aparecerão aqui. Pesquise também nos catálogos online.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                if (_query.isEmpty && _category == 1)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const Text(
                          'Pesquise um cantor, cantora ou banda para abrir sua discografia. Experimente:',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 10),
                        ActionChip(
                          avatar: const Icon(Icons.person_search_rounded, size: 18),
                          label: const Text('JVKE'),
                          onPressed: () {
                            _controller.text = 'JVKE';
                            _queryChanged('JVKE');
                          },
                        ),
                      ],
                    ),
                  ),
                if (_query.isEmpty && _category == 2)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(24, 0, 24, 24),
                    child: Text(
                      'Digite o número ou o título de um hino para procurar cifras publicadas e autorizadas.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                  ),
                if (_query.trim().length < 2 && _category != 2)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(24, 18, 24, 12),
                    child: Text(
                      'Digite pelo menos duas letras para pesquisar no catálogo online.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white38, fontSize: 12),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
