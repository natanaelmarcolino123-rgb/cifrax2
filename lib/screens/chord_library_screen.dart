import 'package:flutter/material.dart';

class ChordLibraryScreen extends StatefulWidget {
  const ChordLibraryScreen({super.key});

  @override
  State<ChordLibraryScreen> createState() => _ChordLibraryScreenState();
}

class _ChordLibraryScreenState extends State<ChordLibraryScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  static const _chords = <_ChordData>[
    _ChordData('A', [-1, 0, 2, 2, 2, 0]),
    _ChordData('Am', [-1, 0, 2, 2, 1, 0]),
    _ChordData('C', [-1, 3, 2, 0, 1, 0]),
    _ChordData('D', [-1, -1, 0, 2, 3, 2]),
    _ChordData('Dm', [-1, -1, 0, 2, 3, 1]),
    _ChordData('E', [0, 2, 2, 1, 0, 0]),
    _ChordData('Em', [0, 2, 2, 0, 0, 0]),
    _ChordData('F', [1, 3, 3, 2, 1, 1]),
    _ChordData('G', [3, 2, 0, 0, 0, 3]),
    _ChordData('B7', [-1, 2, 1, 2, 0, 2]),
    _ChordData('Asus2', [-1, 0, 2, 2, 0, 0]),
    _ChordData('Cadd9', [-1, 3, 2, 0, 3, 0]),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _chords
        .where((chord) => chord.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Biblioteca de acordes')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value.trim()),
              decoration: InputDecoration(
                hintText: 'Buscar acorde (ex.: Am, C, G)',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.close),
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(17),
                ),
              ),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('Nenhum acorde encontrado.'))
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.92,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) =>
                        _ChordCard(chord: filtered[index]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ChordData {
  const _ChordData(this.name, this.frets);
  final String name;
  // Da 6ª à 1ª corda. Zero = solta; número positivo = casa; -1 = abafada.
  final List<int> frets;
}

class _ChordCard extends StatelessWidget {
  const _ChordCard({required this.chord});
  final _ChordData chord;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(
              chord.name,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: accent,
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: CustomPaint(
                painter: _ChordPainter(
                  chord.frets,
                  Theme.of(context).colorScheme.onSurface,
                  accent,
                ),
                size: const Size(130, 130),
              ),
            ),
            const Text(
              'E  A  D  G  B  e',
              style: TextStyle(fontSize: 10, color: Colors.white60),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChordPainter extends CustomPainter {
  _ChordPainter(this.frets, this.color, this.accent);
  final List<int> frets;
  final Color color;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = color.withValues(alpha: 0.75)
      ..strokeWidth = 1.2;
    final left = 12.0;
    final right = size.width - 12.0;
    final top = 18.0;
    final bottom = size.height - 12.0;
    final stringGap = (right - left) / 5;
    final fretGap = (bottom - top) / 5;

    for (var i = 0; i < 6; i++) {
      final x = left + i * stringGap;
      canvas.drawLine(Offset(x, top), Offset(x, bottom), line);
    }
    for (var i = 0; i <= 5; i++) {
      final y = top + i * fretGap;
      final paint = Paint()
        ..color = color.withValues(alpha: i == 0 ? 0.95 : 0.55)
        ..strokeWidth = i == 0 ? 3 : 1.1;
      canvas.drawLine(Offset(left, y), Offset(right, y), paint);
    }

    for (var i = 0; i < frets.length; i++) {
      final fret = frets[i];
      final x = left + i * stringGap;
      if (fret == 0) {
        canvas.drawCircle(
          Offset(x, 8),
          3.5,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
      } else if (fret > 0) {
        canvas.drawCircle(
          Offset(x, top + (fret - 0.5) * fretGap),
          5.5,
          Paint()..color = accent,
        );
      } else {
        final mark = TextPainter(
          text: TextSpan(text: '×', style: TextStyle(color: color, fontSize: 13)),
          textDirection: TextDirection.ltr,
        )..layout();
        mark.paint(canvas, Offset(x - mark.width / 2, 0));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ChordPainter oldDelegate) =>
      oldDelegate.frets != frets ||
      oldDelegate.color != color ||
      oldDelegate.accent != accent;
}
