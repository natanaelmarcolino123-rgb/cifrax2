import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/song.dart';

class SongDetailScreen extends StatefulWidget {
  const SongDetailScreen({
    super.key,
    required this.song,
    required this.isFavorite,
    required this.onFavoriteChanged,
  });

  final Song song;
  final bool isFavorite;
  final ValueChanged<bool> onFavoriteChanged;

  @override
  State<SongDetailScreen> createState() => _SongDetailScreenState();
}

class _SongDetailScreenState extends State<SongDetailScreen> {
  static const _notes = [
    'C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'
  ];

  static final _chordPattern = RegExp(
    r'(?<![A-Za-z0-9])([A-G](?:#|b)?)(maj(?:7|9|11|13)?|m(?:7b5|7|9|11|13)?|dim|aug|sus2|sus4|sus|add9|add11|6|7|9|11|13)?(\((?:add)?(?:b|#)?(?:5|9|11|13)\))?(?:/([A-G](?:#|b)?))?(?![A-Za-z0-9])',
  );

  static final _chordTokenPattern = RegExp(
    r'^[A-G](?:#|b)?(?:maj(?:7|9|11|13)?|m(?:7b5|7|9|11|13)?|dim|aug|sus2|sus4|sus|add9|add11|6|7|9|11|13)?(?:\((?:add)?(?:b|#)?(?:5|9|11|13)\))?(?:/[A-G](?:#|b)?)?$',
  );

  late bool _isFavorite;
  int _transpose = 0;
  int _capo = 0;
  bool _autoScroll = false;
  final ScrollController _scrollController = ScrollController();
  Timer? _scrollTimer;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.isFavorite;
  }

  @override
  void didUpdateWidget(covariant SongDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isFavorite != widget.isFavorite) {
      _isFavorite = widget.isFavorite;
    }
  }

  @override
  void dispose() {
    _scrollTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  String _transposeRoot(String root) {
    const enharmonic = <String, String>{
      'Db': 'C#',
      'Eb': 'D#',
      'Gb': 'F#',
      'Ab': 'G#',
      'Bb': 'A#',
    };
    final normalized = enharmonic[root] ?? root;
    final index = _notes.indexOf(normalized);
    if (index < 0) return root;
    return _notes[(index + _transpose % 12 + 12) % 12];
  }

  String _transposeText(String text) {
    if (_transpose == 0) return text;

    return text.split('\n').map((line) {
      final leading = RegExp(r'^\s*').firstMatch(line)!.group(0)!;
      final unindented = line.substring(leading.length);
      final section = RegExp(r'^(\[[^\]]+\]\s*)').firstMatch(unindented);
      final prefix = section?.group(0) ?? '';
      final chordLine = unindented.substring(prefix.length);
      final tokens = chordLine.trim().isEmpty
          ? <String>[]
          : chordLine.trim().split(RegExp(r'\s+'));
      final isChordLine = tokens.isNotEmpty &&
          tokens.every((token) => _chordTokenPattern.hasMatch(token));

      if (!isChordLine) return line;

      final changed = chordLine.replaceAllMapped(_chordPattern, (match) {
        final root = _transposeRoot(match.group(1)!);
        final suffix = match.group(2) ?? '';
        final extension = match.group(3) ?? '';
        final bass = match.group(4);
        return '${root}${suffix}${extension}'
            '${bass == null ? '' : '/${_transposeRoot(bass)}'}';
      });
      return leading + prefix + changed;
    }).join('\n');
  }

  void _toggleFavorite() {
    setState(() => _isFavorite = !_isFavorite);
    widget.onFavoriteChanged(_isFavorite);
  }

  Future<void> _copyChordSheet() async {
    await Clipboard.setData(
      ClipboardData(text: _transposeText(widget.song.content)),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Cifra copiada.')),
    );
  }

  void _toggleAutoScroll() {
    if (_autoScroll) {
      _scrollTimer?.cancel();
      setState(() => _autoScroll = false);
      return;
    }
    if (!_scrollController.hasClients ||
        _scrollController.position.maxScrollExtent <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Esta cifra não precisa de rolagem.')),
      );
      return;
    }
    setState(() => _autoScroll = true);
    _scrollTimer?.cancel();
    _scrollTimer = Timer.periodic(const Duration(milliseconds: 80), (_) {
      if (!mounted || !_scrollController.hasClients) return;
      final position = _scrollController.position;
      final next = position.pixels + 1.2;
      if (next >= position.maxScrollExtent) {
        _scrollController.jumpTo(position.maxScrollExtent);
        _scrollTimer?.cancel();
        setState(() => _autoScroll = false);
      } else {
        _scrollController.jumpTo(next);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final transposedKey = _transposeText(widget.song.key);
    final accent = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.song.title),
        actions: [
          IconButton(
            tooltip: 'Copiar cifra',
            onPressed: _copyChordSheet,
            icon: const Icon(Icons.copy_outlined),
          ),
          IconButton(
            tooltip: _isFavorite
                ? 'Remover dos favoritos'
                : 'Adicionar aos favoritos',
            onPressed: _toggleFavorite,
            icon: Icon(_isFavorite ? Icons.favorite : Icons.favorite_border),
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
                Text(
                  widget.song.artist,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.65)),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _ControlButton(
                      icon: Icons.remove,
                      label: 'Tom',
                      onTap: () => setState(() => _transpose--),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        transposedKey,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    _ControlButton(
                      icon: Icons.add,
                      label: 'Tom',
                      onTap: () => setState(() => _transpose++),
                    ),
                    const Spacer(),
                    DropdownButton<int>(
                      value: _capo,
                      underline: const SizedBox.shrink(),
                      items: List.generate(
                        13,
                        (index) => DropdownMenuItem(
                          value: index,
                          child: Text(index == 0 ? 'Sem capo' : 'Capo $index'),
                        ),
                      ),
                      onChanged: (value) =>
                          setState(() => _capo = value ?? 0),
                    ),
                  ],
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: _toggleAutoScroll,
                    icon: Icon(_autoScroll ? Icons.pause : Icons.play_arrow),
                    label: Text(
                      _autoScroll ? 'Pausar rolagem' : 'Rolagem automática',
                    ),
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
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 17,
                  height: 1.7,
                ),
              ),
            ),
          ),
          if (_capo > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                'Capotraste na casa $_capo',
                style: TextStyle(color: accent),
              ),
            ),
        ],
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 10),
        ),
      );
}
