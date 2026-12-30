import 'package:flutter/material.dart';
import '../models/song.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key, required this.favorites, required this.onFavoriteChanged});
  final List<Song> favorites;
  final ValueChanged<Song> onFavoriteChanged;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Minha biblioteca')),
      body: favorites.isEmpty
          ? const Center(child: Padding(padding: EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.library_music_outlined, size: 52), SizedBox(height: 12), Text('Suas músicas favoritas aparecerão aqui.', textAlign: TextAlign.center)])))
          : ListView.builder(
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final song = favorites[index];
                return ListTile(
                  leading: const Icon(Icons.music_note),
                  title: Text(song.title),
                  subtitle: Text(song.artist),
                  trailing: IconButton(icon: const Icon(Icons.favorite), onPressed: () => onFavoriteChanged(song)),
                  onTap: () => Navigator.pushNamed(context, '/song', arguments: song),
                );
              },
            ),
    );
  }
}
