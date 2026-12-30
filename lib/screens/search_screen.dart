import 'package:flutter/material.dart';
import '../data/sample_songs.dart';
import '../models/song.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, required this.isFavorite, required this.onFavoriteChanged});
  final bool Function(String id) isFavorite;
  final ValueChanged<Song> onFavoriteChanged;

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
    final results = sampleSongs.where((song) => '${song.title} ${song.artist}'.toLowerCase().contains(_query.toLowerCase())).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Buscar músicas')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _controller,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Digite música ou artista',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isEmpty ? null : IconButton(icon: const Icon(Icons.close), onPressed: () { _controller.clear(); setState(() => _query = ''); }),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ),
        Expanded(
          child: results.isEmpty
              ? const Center(child: Text('Nenhuma música encontrada.'))
              : ListView.builder(
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    final song = results[index];
                    return ListTile(
                      leading: const CircleAvatar(child: Icon(Icons.music_note)),
                      title: Text(song.title),
                      subtitle: Text('${song.artist} • Tom ${song.key}'),
                      trailing: IconButton(
                        icon: Icon(widget.isFavorite(song.id) ? Icons.favorite : Icons.favorite_border),
                        onPressed: () => widget.onFavoriteChanged(song),
                      ),
                      onTap: () => Navigator.pushNamed(context, '/song', arguments: song),
                    );
                  },
                ),
        ),
      ]),
    );
  }
}
