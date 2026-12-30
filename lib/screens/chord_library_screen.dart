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
    _ChordData('A', [-1, 0, 2, 2, 2, 0], [0, 0, 1, 2, 3, 0], 'Lá maior', 'Aberto',
        ['Indicador na 2ª casa da corda D.', 'Médio na 2ª casa da corda G.', 'Anelar na 2ª casa da corda B.', 'Toque da 5ª até a 1ª corda.']),
    _ChordData('Am', [-1, 0, 2, 2, 1, 0], [0, 0, 2, 3, 1, 0], 'Lá menor', 'Aberto',
        ['Indicador na 1ª casa da corda B.', 'Médio na 2ª casa da corda D.', 'Anelar na 2ª casa da corda G.', 'Toque da 5ª até a 1ª corda.']),
    _ChordData('C', [-1, 3, 2, 0, 1, 0], [0, 3, 2, 0, 1, 0], 'Dó maior', 'Aberto',
        ['Indicador na 1ª casa da corda B.', 'Médio na 2ª casa da corda D.', 'Anelar na 3ª casa da corda A.', 'Toque da 5ª até a 1ª corda.']),
    _ChordData('D', [-1, -1, 0, 2, 3, 2], [0, 0, 0, 1, 3, 2], 'Ré maior', 'Aberto',
        ['Indicador na 2ª casa da corda G.', 'Anelar na 3ª casa da corda B.', 'Médio na 2ª casa da corda e aguda.', 'Toque apenas as quatro cordas mais agudas.']),
    _ChordData('Dm', [-1, -1, 0, 2, 3, 1], [0, 0, 0, 2, 3, 1], 'Ré menor', 'Aberto',
        ['Indicador na 1ª casa da corda e aguda.', 'Médio na 2ª casa da corda G.', 'Anelar na 3ª casa da corda B.', 'Toque apenas as quatro cordas mais agudas.']),
    _ChordData('E', [0, 2, 2, 1, 0, 0], [0, 2, 3, 1, 0, 0], 'Mi maior', 'Aberto',
        ['Indicador na 1ª casa da corda G.', 'Médio na 2ª casa da corda A.', 'Anelar na 2ª casa da corda D.', 'Toque todas as cordas.']),
    _ChordData('Em', [0, 2, 2, 0, 0, 0], [0, 2, 3, 0, 0, 0], 'Mi menor', 'Aberto',
        ['Médio na 2ª casa da corda A.', 'Anelar na 2ª casa da corda D.', 'Toque todas as cordas.']),
    _ChordData('F', [1, 3, 3, 2, 1, 1], [1, 3, 4, 2, 1, 1], 'Fá maior', 'Pestana',
        ['Faça uma pestana com o indicador na 1ª casa.', 'Médio na 2ª casa da corda G.', 'Anelar na 3ª casa da corda A.', 'Mindinho na 3ª casa da corda D.', 'Pressione sem tensionar o punho.']),
    _ChordData('G', [3, 2, 0, 0, 0, 3], [2, 1, 0, 0, 0, 3], 'Sol maior', 'Aberto',
        ['Indicador na 2ª casa da corda A.', 'Médio na 3ª casa da corda E grave.', 'Anelar na 3ª casa da corda e aguda.', 'Toque todas as cordas.']),
    _ChordData('B7', [-1, 2, 1, 2, 0, 2], [0, 2, 1, 3, 0, 4], 'Si com sétima', 'Aberto',
        ['Indicador na 1ª casa da corda D.', 'Médio na 2ª casa da corda A.', 'Anelar na 2ª casa da corda G.', 'Mindinho na 2ª casa da corda e aguda.', 'Evite tocar a 6ª corda.']),
    _ChordData('Asus2', [-1, 0, 2, 2, 0, 0], [0, 0, 2, 3, 0, 0], 'Lá suspenso 2', 'Aberto',
        ['Médio na 2ª casa da corda D.', 'Anelar na 2ª casa da corda G.', 'Deixe as demais cordas indicadas soltas.', 'Toque da 5ª até a 1ª corda.']),
    _ChordData('Cadd9', [-1, 3, 2, 0, 3, 0], [0, 3, 2, 0, 4, 0], 'Dó com nona adicionada', 'Aberto',
        ['Indicador na 2ª casa da corda D.', 'Médio na 3ª casa da corda A.', 'Mindinho na 3ª casa da corda B.', 'Toque da 5ª até a 1ª corda.']),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showChord(_ChordData chord) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF171827),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(chord.name,
                              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900)),
                          const SizedBox(height: 4),
                          Text(chord.fullName,
                              style: const TextStyle(color: Colors.white70, fontSize: 14)),
                        ],
                      ),
                    ),
                    _Tag(label: chord.kind),
                  ],
                ),
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10121F),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: const Color(0x33A78BFA)),
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 218,
                        child: CustomPaint(
                          painter: _ChordPainter(chord),
                          size: const Size(280, 218),
                        ),
                      ),
                      const Text('E  A  D  G  B  e',
                          style: TextStyle(color: Colors.white54, fontSize: 12, letterSpacing: 3)),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const Text('COMO FAZER',
                    style: TextStyle(color: Color(0xFFA78BFA), fontWeight: FontWeight.w900,
                        letterSpacing: 1.5, fontSize: 11)),
                const SizedBox(height: 12),
                for (var i = 0; i < chord.steps.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 11),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 25,
                          height: 25,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0x22A78BFA),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text((i + 1).toString(),
                              style: const TextStyle(color: Color(0xFFA78BFA), fontWeight: FontWeight.w800)),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Text(chord.steps[i],
                                style: const TextStyle(color: Colors.white, height: 1.35)),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 8),
                const Text(
                  'Dica: pressione perto do traste, sem ficar em cima dele. Toque corda por corda para conferir se todas soam limpas.',
                  style: TextStyle(color: Colors.white54, fontSize: 12, height: 1.45),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _chords
        .where((chord) =>
            chord.name.toLowerCase().contains(_query.toLowerCase()) ||
            chord.fullName.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Biblioteca de acordes')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value.trim()),
              decoration: InputDecoration(
                hintText: 'Buscar acorde ou nome (ex.: Am, Dó)',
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
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
              ),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('Nenhum acorde encontrado.'))
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 26),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.78,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 14,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final chord = filtered[index];
                      return _ChordCard(chord: chord, onTap: () => _showChord(chord));
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _ChordData {
  const _ChordData(this.name, this.frets, this.fingers, this.fullName, this.kind, this.steps);
  final String name;
  // Cordas da 6ª (E grave) à 1ª (e aguda): -1 abafada, 0 solta.
  final List<int> frets;
  // Número do dedo: 1 indicador, 2 médio, 3 anelar, 4 mindinho.
  final List<int> fingers;
  final String fullName;
  final String kind;
  final List<String> steps;
}

class _ChordCard extends StatelessWidget {
  const _ChordCard({required this.chord, required this.onTap});
  final _ChordData chord;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF171827),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 13, 10, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0x2EA78BFA)),
          ),
          child: Column(
            children: [
              Text(chord.name,
                  style: const TextStyle(color: Color(0xFFA78BFA), fontSize: 23, fontWeight: FontWeight.w900)),
              const SizedBox(height: 2),
              Text(chord.kind,
                  style: const TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.w600)),
              const SizedBox(height: 5),
              Expanded(
                child: CustomPaint(
                  painter: _ChordPainter(chord),
                  size: const Size(150, 150),
                ),
              ),
              const SizedBox(height: 3),
              const Text('TOQUE PARA VER COMO FAZER',
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.white54, fontSize: 8,
                      letterSpacing: 0.7, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: const Color(0x22A78BFA),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: const Color(0x55A78BFA)),
        ),
        child: Text(label,
            style: const TextStyle(color: Color(0xFFA78BFA), fontSize: 10, fontWeight: FontWeight.w800)),
      );
}

class _ChordPainter extends CustomPainter {
  _ChordPainter(this.chord);
  final _ChordData chord;
  static const _accent = Color(0xFFA78BFA);
  static const _ink = Color(0xFFF5F3FF);

  @override
  void paint(Canvas canvas, Size size) {
    final left = size.width * 0.10;
    final right = size.width * 0.90;
    final top = size.height * 0.20;
    final bottom = size.height * 0.88;
    final stringGap = (right - left) / 5;
    final fretGap = (bottom - top) / 5;

    for (var i = 0; i < 6; i++) {
      final x = left + i * stringGap;
      canvas.drawLine(Offset(x, top), Offset(x, bottom),
          Paint()..color = _ink.withValues(alpha: 0.78)
            ..strokeWidth = i == 0 || i == 5 ? 1.7 : 1.15);
    }
    for (var i = 0; i <= 5; i++) {
      final y = top + i * fretGap;
      canvas.drawLine(Offset(left, y), Offset(right, y),
          Paint()..color = _ink.withValues(alpha: i == 0 ? 0.98 : 0.58)
            ..strokeWidth = i == 0 ? 3.5 : 1.2);
    }

    for (var i = 0; i < 6; i++) {
      final x = left + i * stringGap;
      final fret = chord.frets[i];
      if (fret == -1) {
        _drawLabel(canvas, '×', Offset(x, top - 22), 16, _ink);
      } else if (fret == 0) {
        canvas.drawCircle(Offset(x, top - 13), 5.5,
            Paint()..color = _ink..style = PaintingStyle.stroke..strokeWidth = 1.7);
      } else {
        final y = top + (fret - 0.5) * fretGap;
        canvas.drawCircle(Offset(x, y), size.width < 180 ? 7 : 10, Paint()..color = _accent);
        final finger = chord.fingers[i];
        if (finger > 0) {
          _drawLabel(canvas, finger.toString(), Offset(x, y),
              size.width < 180 ? 9 : 12, const Color(0xFF171827), centered: true);
        }
      }
    }

    for (var fret = 1; fret <= 5; fret++) {
      _drawLabel(canvas, fret.toString(),
          Offset(left - 17, top + (fret - 0.5) * fretGap), 9, Colors.white38);
    }
  }

  void _drawLabel(Canvas canvas, String value, Offset center, double fontSize,
      Color color, {bool centered = false}) {
    final painter = TextPainter(
      text: TextSpan(text: value,
          style: TextStyle(color: color, fontSize: fontSize, fontWeight: FontWeight.w800)),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas,
        Offset(center.dx - painter.width / 2, center.dy - painter.height / 2));
  }

  @override
  bool shouldRepaint(covariant _ChordPainter oldDelegate) =>
      oldDelegate.chord != chord;
}
