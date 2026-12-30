import 'package:flutter/material.dart';
import '../models/repertoire.dart';
import '../models/song.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({
    super.key,
    required this.allSongs,
    required this.favorites,
    required this.repertoires,
    required this.onFavoriteChanged,
    required this.onCreateRepertoire,
    required this.onAddSongToRepertoire,
    required this.onRemoveSongFromRepertoire,
  });

  final List<Song> allSongs;
  final List<Song> favorites;
  final List<Repertoire> repertoires;
  final ValueChanged<Song> onFavoriteChanged;
  final ValueChanged<String> onCreateRepertoire;
  final void Function(String repertoireId, String songId) onAddSongToRepertoire;
  final void Function(String repertoireId, String songId) onRemoveSongFromRepertoire;

  Future<void> _createRepertoire(BuildContext context) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Novo repertório'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 35,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Nome do repertório'),
          onSubmitted: (value) => Navigator.pop(dialogContext, value.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Criar'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name != null && name.trim().isNotEmpty) onCreateRepertoire(name.trim());
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Minha biblioteca'),
          actions: [
            IconButton(
              tooltip: 'Criar repertório',
              onPressed: () => _createRepertoire(context),
              icon: const Icon(Icons.create_new_folder_outlined),
            ),
            const SizedBox(width: 8),
          ],
          bottom: const TabBar(tabs: [
            Tab(text: 'Favoritas', icon: Icon(Icons.favorite_border)),
            Tab(text: 'Repertórios', icon: Icon(Icons.library_music_outlined)),
          ]),
        ),
        body: TabBarView(children: [
          favorites.isEmpty
              ? const _EmptyState(
                  icon: Icons.favorite_border,
                  title: 'Ainda não há favoritas',
                  message:
                      'Abra uma cifra e toque no coração para guardá-la aqui.',
                )
              : ListView.builder(
                  itemCount: favorites.length,
                  itemBuilder: (context, index) {
                    final song = favorites[index];
                    return ListTile(
                      leading: CircleAvatar(
                        child: Icon(song.isCustom ? Icons.edit_note : Icons.music_note),
                      ),
                      title: Text(song.title),
                      subtitle: Text(song.artist + ' • Tom ' + song.key),
                      trailing: IconButton(
                        tooltip: 'Remover das favoritas',
                        icon: const Icon(Icons.favorite),
                        onPressed: () => onFavoriteChanged(song),
                      ),
                      onTap: () =>
                          Navigator.pushNamed(context, '/song', arguments: song),
                    );
                  },
                ),
          repertoires.isEmpty
              ? const _EmptyState(
                  icon: Icons.queue_music,
                  title: 'Monte seu primeiro repertório',
                  message:
                      'Crie uma lista para organizar as músicas dos ensaios e apresentações.',
                )
              : ListView.builder(
                  itemCount: repertoires.length,
                  itemBuilder: (context, index) {
                    final repertoire = repertoires[index];
                    return ListTile(
                      leading: const CircleAvatar(child: Icon(Icons.queue_music)),
                      title: Text(repertoire.name),
                      subtitle: Text(
                        '${repertoire.songIds.length}'
                        '${repertoire.songIds.length == 1 ? ' música' : ' músicas'}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => RepertoireDetailScreen(
                            repertoire: repertoire,
                            allSongs: allSongs,
                            onAddSong: onAddSongToRepertoire,
                            onRemoveSong: onRemoveSongFromRepertoire,
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ]),
      ),
    );
  }
}

class RepertoireDetailScreen extends StatefulWidget {
  const RepertoireDetailScreen({
    super.key,
    required this.repertoire,
    required this.allSongs,
    required this.onAddSong,
    required this.onRemoveSong,
  });

  final Repertoire repertoire;
  final List<Song> allSongs;
  final void Function(String repertoireId, String songId) onAddSong;
  final void Function(String repertoireId, String songId) onRemoveSong;

  @override
  State<RepertoireDetailScreen> createState() => _RepertoireDetailScreenState();
}

class _RepertoireDetailScreenState extends State<RepertoireDetailScreen> {
  late List<String> _songIds;

  @override
  void initState() {
    super.initState();
    _songIds = List<String>.of(widget.repertoire.songIds);
  }

  Future<void> _addSong() async {
    final available = widget.allSongs
        .where((song) => !_songIds.contains(song.id))
        .toList();
    if (available.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Todas as cifras já foram adicionadas.')),
      );
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'Adicionar música',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            for (final song in available)
              ListTile(
                leading: Icon(
                  song.isCustom ? Icons.edit_note : Icons.music_note,
                ),
                title: Text(song.title),
                subtitle: Text(song.artist),
                trailing: const Icon(Icons.add),
                onTap: () {
                  widget.onAddSong(widget.repertoire.id, song.id);
                  setState(() => _songIds.add(song.id));
                  Navigator.pop(sheetContext);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final songs = widget.allSongs
        .where((song) => _songIds.contains(song.id))
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text(widget.repertoire.name)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addSong,
        icon: const Icon(Icons.add),
        label: const Text('Adicionar música'),
      ),
      body: songs.isEmpty
          ? const _EmptyState(
              icon: Icons.queue_music,
              title: 'Repertório vazio',
              message: 'Adicione músicas para montar esta lista.',
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 88, top: 8),
              itemCount: songs.length,
              itemBuilder: (context, index) {
                final song = songs[index];
                return ListTile(
                  leading: Icon(
                    song.isCustom ? Icons.edit_note : Icons.music_note,
                  ),
                  title: Text(song.title),
                  subtitle: Text(song.artist + ' • Tom ' + song.key),
                  trailing: IconButton(
                    tooltip: 'Remover do repertório',
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: () {
                      widget.onRemoveSong(widget.repertoire.id, song.id);
                      setState(() => _songIds.remove(song.id));
                    },
                  ),
                  onTap: () =>
                      Navigator.pushNamed(context, '/song', arguments: song),
                );
              },
            ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 52,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.68)),
            ),
          ],
        ),
      ),
    );
  }
}
