import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/song.dart';
import '../services/chord_transposer.dart';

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
  late bool _isFavorite;
  int _transpose = 0;
  int _capo = 0;
  double _fontSize = 18;
  bool _autoScroll = false;
  final ScrollController _scrollController = ScrollController();
  Timer? _scrollTimer;

  int get _shapeOffset => _transpose - _capo;

  String get _soundingKey =>
      ChordTransposer.transposeChord(widget.song.key, _transpose);

  String get _shapeKey =>
      ChordTransposer.transposeChord(widget.song.key, _shapeOffset);

  String get _displayContent =>
      ChordTransposer.transposeText(widget.song.content, _shapeOffset);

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

  bool _isChordLine(String line) {
    final tokens = line.trim().split(RegExp(r'\s+'));
    return tokens.isNotEmpty && tokens.every(ChordTransposer.isChordToken);
  }

  List<TextSpan> _buildLyricsSpans(Color accent) {
    final lines = _displayContent.split('\n');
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
          text: label + '\n',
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
      // Fonte monoespaçada mantém os intervalos da cifra previsíveis.
      final parts = RegExp(r'\S+|\s+').allMatches(line);
      return TextSpan(
        text: '',
        style: TextStyle(
          color: accent,
          fontFamily: 'monospace',
          fontSize: _fontSize * 0.88,
          fontWeight: FontWeight.w800,
          height: 2.15,
        ),
        children: [
          for (final part in parts)
            if (ChordTransposer.isChordToken(part.group(0)!))
              TextSpan(
                text: part.group(0)!,
                style: TextStyle(
                  color: accent,
                  fontWeight: FontWeight.w900,
                  backgroundColor: accent.withValues(alpha: 0.16),
                ),
              )
            else
              TextSpan(text: part.group(0)!),
          const TextSpan(text: '\n'),
        ],
      );
    }
    return TextSpan(
      text: line + '\n',
      style: TextStyle(
        color: const Color(0xFFF0EFF8),
        fontSize: _fontSize,
        height: 1.72,
        letterSpacing: 0.1,
      ),
    );
  }

  void _toggleFavorite() {
    setState(() => _isFavorite = !_isFavorite);
    widget.onFavoriteChanged(_isFavorite);
  }

  Future<void> _copyChordSheet() async {
    await Clipboard.setData(ClipboardData(text: _displayContent));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _capo == 0
              ? 'Cifra copiada no tom selecionado.'
              : 'Cifra copiada com as formas para capotraste $_capo.',
        ),
      ),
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
              _isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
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
                const SizedBox(height: 11),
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
                              'TOM QUE SOA',
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 9,
                                letterSpacing: 1.2,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _soundingKey,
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
                  ],
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    const Icon(
                      Icons.music_note_rounded,
                      color: Color(0xFF55D6E8),
                      size: 19,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Capotraste',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    DropdownButton<int>(
                      value: _capo,
                      underline: const SizedBox.shrink(),
                      borderRadius: BorderRadius.circular(14),
                      items: List.generate(
                        13,
                        (index) => DropdownMenuItem(
                          value: index,
                          child: Text(index == 0 ? 'Desligado' : 'Casa $index'),
                        ),
                      ),
                      onChanged: (value) =>
                          setState(() => _capo = value ?? 0),
                    ),
                  ],
                ),
                if (_capo > 0)
                  Padding(
                    padding: const EdgeInsets.only(left: 2, top: 1),
                    child: Text(
                      'Com capo $_capo, faça as formas de $_shapeKey para soar em $_soundingKey.',
                      style: TextStyle(
                        color: accent,
                        fontSize: 10,
                        height: 1.35,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                const SizedBox(height: 9),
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
                      icon: _autoScroll
                          ? Icons.pause_circle_outline_rounded
                          : Icons.play_circle_outline_rounded,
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
                Text(
                  'Formas: ' + _shapeKey,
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
            child: widget.song.hasChordSheet
                ? SingleChildScrollView(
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
                  )
                : Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.library_music_outlined,
                            size: 48,
                            color: Color(0xFF55D6E8),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'Música encontrada',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Esta música já está no catálogo, mas ainda não possui uma cifra autorizada para exibição.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white70,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 14),
                          OutlinedButton.icon(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.search_rounded),
                            label: const Text('Voltar ao catálogo'),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
