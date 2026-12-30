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
  double _fontSize = 18;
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

  bool _isChordLine(String line) {
    final tokens = line.trim().split(RegExp(r'\s+'));
    return tokens.isNotEmpty &&
        tokens.every((token) => _chordTokenPattern.hasMatch(token));
  }

  List<TextSpan> _buildLyricsSpans(Color accent) {
    final lines = _transposeText(widget.song.content).split('\n');
    final spans = <TextSpan>[];

    for (final line in lines) {
      if (line.trim().isEmpty) {
        spans.add(const TextSpan(text: '\n'));
        continue;
      }

      final section = RegExp(r'^(\s*\[[^\]]+\])\s*(.*)$').firstMatch(line);
      if (section != null) {
        final label = section.group(1)!;
        final remainder = section.group(2) ?? '';
        spans.add(TextSpan(
          text: '$label\n',
          style: TextStyle(
            color: accent,
            fontSize: _fontSize * 0.82,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.3,
            height: 1.7,
          ),
        ));
        if (remainder.trim().isNotEmpty) {
          spans.add(_lineSpan(remainder, accent));
        }
        continue;
      }

      spans.add(_lineSpan(line, accent));
    }
    return spans;
  }

  TextSpan _lineSpan(String line, Color accent) {
    if (_isChordLine(line)) {
      return TextSpan(
        text: '$line\n',
        style: TextStyle(
          color: accent,
          fontSize: _fontSize * 0.86,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.7,
          height: 1.75,
          backgroundColor: accent.withValues(alpha: 0.10),
        ),
      );
    }
    return TextSpan(
      text: '$line\n',
      style: TextStyle(
        color: const Color(0xFFF0EFF8),
        fontSize: _fontSize,
        height: 1.68,
        letterSpacing: 0.1,
      ),
    );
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
      const SnackBar(content: Text('Cifra copiada com o tom selecionado.')),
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
      final next = position.pixels + 1.0;
      if (next >= position.maxScrollExtent) {
        _scrollController.jumpTo(position.maxScrollExtent);
        _scrollTimer?.cancel();
        setState(() => _autoScroll = false);
      } else {
        _scrollController.jumpTo(next);
      }
    });
  }

  Widget _toolButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    bool selected = false,
  }) {
    final accent = Theme.of(context).colorScheme.primary;
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 17),
      label: Text(label, style: const TextStyle(fontSize: 11)),
      style: OutlinedButton.styleFrom(
        foregroundColor: selected ? accent : Colors.white70,
        side: BorderSide(
          color: selected ? accent.withValues(alpha: 0.75) : Colors.white12,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        visualDensity: VisualDensity.compact,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final transposedKey = _transposeText(widget.song.key);
    final accent = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'TOCANDO AGORA',
              style: TextStyle(
                color: Color(0xFF55D6E8),
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
              ),
            ),
            Text(
              widget.song.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Copiar cifra',
            onPressed: _copyChordSheet,
            icon: const Icon(Icons.content_copy_rounded),
          ),
          IconButton(
            tooltip: _isFavorite
                ? 'Remover dos favoritos'
                : 'Adicionar aos favoritos',
            onPressed: _toggleFavorite,
            icon: Icon(
              _isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            padding: const EdgeInsets.fromLTRB(15, 14, 15, 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                colors: [Color(0xFF27213E), Color(0xFF171827)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(color: accent.withValues(alpha: 0.28)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.song.artist,
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Diminuir um semitom',
                      onPressed: () => setState(() => _transpose--),
                      icon: const Icon(Icons.remove_circle_outline_rounded),
                    ),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'TOM',
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 9,
                                letterSpacing: 1.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              transposedKey,
                              style: TextStyle(
                                color: accent,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Aumentar um semitom',
                      onPressed: () => setState(() => _transpose++),
                      icon: const Icon(Icons.add_circle_outline_rounded),
                    ),
                    const SizedBox(width: 8),
                    DropdownButton<int>(
                      value: _capo,
                      underline: const SizedBox.shrink(),
                      borderRadius: BorderRadius.circular(14),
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
                const SizedBox(height: 10),
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: [
                    _toolButton(
                      icon: Icons.text_decrease_rounded,
                      label: 'A−',
                      onPressed: () => setState(
                        () => _fontSize =
                            (_fontSize - 1).clamp(14, 26).toDouble(),
                      ),
                    ),
                    _toolButton(
                      icon: Icons.text_increase_rounded,
                      label: 'A+',
                      onPressed: () => setState(
                        () => _fontSize =
                            (_fontSize + 1).clamp(14, 26).toDouble(),
                      ),
                    ),
                    _toolButton(
                      icon: Icons.play_circle_outline_rounded,
                      label: _autoScroll ? 'Pausar' : 'Rolar',
                      selected: _autoScroll,
                      onPressed: _toggleAutoScroll,
                    ),
                    _toolButton(
                      icon: Icons.copy_rounded,
                      label: 'Copiar',
                      onPressed: _copyChordSheet,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 17,
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(width: 9),
                const Text(
                  'LETRA E ACORDES',
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 10,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                if (_capo > 0)
                  Text(
                    'Capo na casa $_capo',
                    style: TextStyle(
                      color: accent,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 34),
              child: SelectableText.rich(
                TextSpan(children: _buildLyricsSpans(accent)),
                textAlign: TextAlign.left,
                style: TextStyle(
                  fontFamily: 'sans-serif',
                  color: Colors.white,
                  fontSize: _fontSize,
                  height: 1.6,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
