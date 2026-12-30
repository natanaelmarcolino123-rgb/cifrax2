import 'dart:async';
import 'package:flutter/material.dart';
import '../models/song.dart';

class SongDetailScreen extends StatefulWidget {
  const SongDetailScreen({super.key, required this.song, required this.isFavorite, required this.onFavoriteChanged});

  final Song song;
  final bool isFavorite;
  final ValueChanged<bool> onFavoriteChanged;

  @override
  State<SongDetailScreen> createState() => _SongDetailScreenState();
}

class _SongDetailScreenState extends State<SongDetailScreen> {
  static const _notes = ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'];
  late int _transpose;
  int _capo = 0;
  bool _autoScroll = false;
  final ScrollController _scrollController = ScrollController();
  Timer? _scrollTimer;

  @override
  void initState() {
    super.initState();
    _transpose = 0;
  }

  @override
  void dispose() {
    _scrollTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  String _transposeText(String text) {
    final pattern = RegExp(r'(?<![A-Za-z])([A-G])([#b]?)(m?7?(?:sus[24]?|add\d+)?)(?![A-Za-z])');
    return text.replaceAllMapped(pattern, (match) {
      final root = '${match.group(1)}${match.group(2)}';
      final normalized = root.replaceAll('Db', 'C#').replaceAll('Eb', 'D#').replaceAll('Gb', 'F#').replaceAll('Ab', 'G#').replaceAll('Bb', 'A#');
      final index = _notes.indexOf(normalized);
      if (index < 0) return match.group(0)!;
      final next = _notes[(index + _transpose % 12 + 12) % 12];
      return '$next${match.group(3) ?? ''}';
    });
  }

  void _toggleAutoScroll() {
    setState(() => _autoScroll = !_autoScroll);
    _scrollTimer?.cancel();
    if (_autoScroll) {
      _scrollTimer = Timer.periodic(const Duration(milliseconds: 80), (_) {
        if (!_scrollController.hasClients) return;
        final next = _scrollController.offset + 1.2;
        if (next >= _scrollController.position.maxScrollExtent) {
          _scrollTimer?.cancel();
          setState(() => _autoScroll = false);
        } else {
          _scrollController.jumpTo(next);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final transposedKey = _transposeText(widget.song.key);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.song.title),
        actions: [
          IconButton(
            tooltip: widget.isFavorite ? 'Remover dos favoritos' : 'Adicionar aos favoritos',
            onPressed: () => widget.onFavoriteChanged(!widget.isFavorite),
            icon: Icon(widget.isFavorite ? Icons.favorite : Icons.favorite_border),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.song.artist, style: TextStyle(color: Colors.white.withOpacity(0.65))),
                const SizedBox(height: 12),
                Row(children: [
                  _ControlButton(icon: Icons.remove, label: 'Tom', onTap: () => setState(() => _transpose--)),
                  Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text(transposedKey, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                  _ControlButton(icon: Icons.add, label: 'Tom', onTap: () => setState(() => _transpose++)),
                  const Spacer(),
                  DropdownButton<int>(
                    value: _capo,
                    underline: const SizedBox.shrink(),
                    items: List.generate(13, (i) => DropdownMenuItem(value: i, child: Text('Capo $i'))),
                    onChanged: (value) => setState(() => _capo = value ?? 0),
                  ),
                ]),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: _toggleAutoScroll,
                    icon: Icon(_autoScroll ? Icons.pause : Icons.play_arrow),
                    label: Text(_autoScroll ? 'Pausar rolagem' : 'Rolagem automática'),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.all(20),
              child: SelectableText(
                _transposeText(widget.song.content),
                style: const TextStyle(fontFamily: 'monospace', fontSize: 17, height: 1.7),
              ),
            ),
          ),
          if (_capo > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text('Capotraste na casa $_capo', style: TextStyle(color: Theme.of(context).colorScheme.primary)),
            ),
        ],
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onTap,
    icon: Icon(icon, size: 18),
    label: Text(label),
    style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 10)),
  );
}
