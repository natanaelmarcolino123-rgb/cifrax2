import 'dart:async';
import 'package:flutter/material.dart';
import '../models/song.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.songs,
    required this.isFavorite,
    required this.onFavoriteChanged,
    required this.onCreateSong,
    required this.onEditSong,
    required this.onDeleteSong,
  });

  final List<Song> songs;
  final bool Function(String id) isFavorite;
  final ValueChanged<Song> onFavoriteChanged;
  final VoidCallback onCreateSong;
  final ValueChanged<Song> onEditSong;
  final ValueChanged<Song> onDeleteSong;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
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

  @override
  Widget build(BuildContext context) {
    final query = _normalize(_query.trim());
    final results = widget.songs
        .where((song) => _normalize(song.title + ' ' + song.artist).contains(query))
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
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _controller,
              onChanged: (value) => setState(() => _query = value),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Digite música ou artista',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Limpar busca',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _controller.clear();
                          setState(() => _query = '');
                        },
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.library_music_outlined, size: 48),
                          const SizedBox(height: 12),
                          Text(
                            query.isEmpty
                                ? 'Nenhuma cifra disponível.'
                                : 'Nenhuma música encontrada.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Toque em “Criar cifra” para adicionar sua própria música.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.65),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.only(bottom: 100, top: 2),
                    itemCount: results.length,
                    separatorBuilder: (_, __) =>
                        const Divider(height: 1, indent: 72, endIndent: 16),
                    itemBuilder: (context, index) {
                      final song = results[index];
                      return ListTile(
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
                        leading: CircleAvatar(
                          backgroundColor: const Color(0x22A78BFA),
                          child: Icon(
                            song.isCustom ? Icons.edit_note_rounded : Icons.music_note_rounded,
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
                          song.artist + ' • Tom ' + song.key +
                              (song.isCustom ? ' • Minha cifra' : ''),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: widget.isFavorite(song.id)
                                  ? 'Remover dos favoritos'
                                  : 'Adicionar aos favoritos',
                              icon: Icon(
                                widget.isFavorite(song.id)
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                              ),
                              onPressed: () => widget.onFavoriteChanged(song),
                            ),
                            if (song.isCustom)
                              PopupMenuButton<String>(
                                tooltip: 'Opções da cifra',
                                onSelected: (value) {
                                  if (value == 'edit') {
                                    widget.onEditSong(song);
                                  } else if (value == 'delete') {
                                    unawaited(_confirmDelete(song));
                                  }
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: ListTile(
                                      leading: Icon(Icons.edit_outlined),
                                      title: Text('Editar'),
                                      dense: true,
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: ListTile(
                                      leading: Icon(Icons.delete_outline),
                                      title: Text('Excluir'),
                                      dense: true,
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                        onTap: () => Navigator.pushNamed(
                          context,
                          '/song',
                          arguments: song,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
