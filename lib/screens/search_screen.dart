import 'dart:async';
import 'package:flutter/material.dart';

import '../models/song.dart';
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
  Timer? _debounce;
  List<Song> _onlineResults = <Song>[];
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

  void _queryChanged(String value) {
    setState(() {
      _query = value;
      _onlineError = null;
      _onlineSearched = false;
      _onlineResults = <Song>[];
    });
    _debounce?.cancel();

    if (value.trim().length < 2) {
      setState(() => _onlineLoading = false);
      return;
    }

    if (!OnlineCatalogService.isAvailable) {
      setState(() {
        _onlineLoading = false;
        _onlineError = 'Catálogo online indisponível nesta compilação.';
      });
      return;
    }

    setState(() => _onlineLoading = true);
    _debounce = Timer(const Duration(milliseconds: 450), _searchOnline);
  }

  Future<void> _searchOnline() async {
    final query = _query.trim();
    try {
      final results = await OnlineCatalogService.searchSongs(query);
      if (!mounted || query != _query.trim()) return;
      setState(() {
        _onlineResults = results;
        _onlineLoading = false;
        _onlineSearched = true;
        _onlineError = null;
      });
      widget.onOnlineResults(results);
    } catch (_) {
      if (!mounted || query != _query.trim()) return;
      setState(() {
        _onlineLoading = false;
        _onlineSearched = true;
        _onlineError = 'Não foi possível buscar online. Confira a conexão.';
      });
    }
  }

  Future<void> _confirmDelete(Song song) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Excluir cifra?'),
        content: Text('“${song.title}” será removida deste aparelho.'),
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
            '${song.artist} • Tom ${song.key}'
            '${song.isCustom ? ' • Minha cifra' : ''}'
            '${song.isOnline ? ' • Online' : ''}'
            '${song.isOnline && !song.hasChordSheet ? ' • Sem cifra' : ''}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: IconButton(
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
          onTap: () =>
              Navigator.pushNamed(context, '/song', arguments: song),
        ),
        if (song.isCustom)
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 16, bottom: 6),
              child: TextButton.icon(
                onPressed: () {
                  _showSongActions(song);
                },
                icon: const Icon(Icons.more_horiz_rounded, size: 18),
                label: const Text('Editar ou excluir'),
              ),
            ),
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

  @override
  Widget build(BuildContext context) {
    final query = _normalize(_query.trim());
    final localResults = widget.songs
        .where((song) =>
            query.isEmpty ||
            _normalize('${song.title} ${song.artist}').contains(query))
        .toList();
    String identity(Song song) =>
        _normalize('${song.title.trim()}|${song.artist.trim()}');
    final preferredByIdentity = <String, Song>{};
    for (final song in localResults) {
      final key = identity(song);
      final existing = preferredByIdentity[key];
      if (existing == null || song.isOnline) {
        preferredByIdentity[key] = song;
      }
    }
    // O resultado online fornece o ID canonico para favoritos e repertorios.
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
      appBar: AppBar(title: const Text('Buscar músicas')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: widget.onCreateSong,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Criar cifra'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: TextField(
              controller: _controller,
              onChanged: _queryChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Música ou artista',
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
              padding: const EdgeInsets.only(bottom: 100, top: 6),
              children: [
                if (localResults.isNotEmpty) ...[
                  _sectionTitle(
                    query.isEmpty ? 'NO SEU APARELHO' : 'RESULTADOS SALVOS',
                    '${localResults.length}',
                  ),
                  for (final song in visibleLocalResults) _songTile(song),
                ],
                if (remoteOnly.isNotEmpty) ...[
                  _sectionTitle('CATÁLOGO ONLINE', '${remoteOnly.length}'),
                  for (final song in remoteOnly) _songTile(song),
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
                if (_onlineSearched && remoteOnly.isEmpty && localResults.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(28),
                    child: Text(
                      'Nenhuma música encontrada no aparelho ou no catálogo online.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                if (query.isEmpty && localResults.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(28),
                    child: Text(
                      'Suas músicas salvas aparecerão aqui. Use a busca para consultar também o catálogo online.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                if (query.length < 2)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(24, 18, 24, 12),
                    child: Text(
                      'Digite pelo menos duas letras para pesquisar artistas e músicas online.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white38, fontSize: 12),
                    ),
                  ),
                if (_onlineSearched && _onlineResults.isEmpty && localResults.isNotEmpty)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(24, 12, 24, 20),
                    child: Text(
                      'Nenhum resultado adicional no catálogo online.',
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
          Text(count, style: const TextStyle(color: Colors.white38, fontSize: 11)),
        ],
      ),
    );
  }
}
