import 'package:flutter/material.dart';
import '../models/song.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.songs,
    required this.isFavorite,
    required this.onFavoriteChanged,
    required this.onCreateSong,
  });

  final List<Song> songs;
  final bool Function(String id) isFavorite;
  final ValueChanged<Song> onFavoriteChanged;
  final VoidCallback onCreateSong;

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

  @override
  Widget build(BuildContext context) {
    final query = _query.trim().toLowerCase();
    final results = widget.songs
        .where((song) =>
            '${song.title} ${song.artist}'.toLowerCase().contains(query))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Buscar músicas')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: widget.onCreateSong,
        icon: const Icon(Icons.add),
        label: const Text('Criar cifra'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _controller,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Digite música ou artista',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Limpar busca',
                        icon: const Icon(Icons.close),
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
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 96),
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final song = results[index];
                      return ListTile(
                        leading: CircleAvatar(
                          child: Icon(
                            song.isCustom
                                ? Icons.edit_note
                                : Icons.music_note,
                          ),
                        ),
                        title: Text(song.title),
                        subtitle: Text(
                          '${song.artist} • Tom ${song.key}'
                          '${song.isCustom ? ' • Minha cifra' : ''}',
                        ),
                        trailing: IconButton(
                          tooltip: widget.isFavorite(song.id)
                              ? 'Remover dos favoritos'
                              : 'Adicionar aos favoritos',
                          icon: Icon(
                            widget.isFavorite(song.id)
                                ? Icons.favorite
                                : Icons.favorite_border,
                          ),
                          onPressed: () => widget.onFavoriteChanged(song),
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
