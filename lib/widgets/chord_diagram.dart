import 'package:flutter/material.dart';
import '../models/guitar_chord.dart';

class ChordDiagram extends StatelessWidget {
  const ChordDiagram({
    super.key,
    required this.chord,
    this.height = 150,
  });

  final GuitarChord chord;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _ChordDiagramPainter(
          chord: chord,
          accent: Theme.of(context).colorScheme.primary,
          lineColor: const Color(0xFFF5F3FF),
          mutedColor: Colors.white70,
        ),
      ),
    );
  }
}

class _ChordDiagramPainter extends CustomPainter {
  const _ChordDiagramPainter({
    required this.chord,
    required this.accent,
    required this.lineColor,
    required this.mutedColor,
  });

  final GuitarChord chord;
  final Color accent;
  final Color lineColor;
  final Color mutedColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final left = size.width * 0.13;
    final right = size.width * 0.94;
    final top = size.height * 0.19;
    final bottom = size.height * 0.91;
    final stringGap = (right - left) / 5;
    final fretGap = (bottom - top) / 5;

    for (var stringIndex = 0; stringIndex < 6; stringIndex++) {
      final x = left + stringIndex * stringGap;
      canvas.drawLine(
        Offset(x, top),
        Offset(x, bottom),
        Paint()
          ..color = lineColor.withValues(alpha: 0.78)
          ..strokeWidth = stringIndex == 0 || stringIndex == 5 ? 1.8 : 1.25,
      );
    }

    for (var fretIndex = 0; fretIndex <= 5; fretIndex++) {
      final y = top + fretIndex * fretGap;
      final isNut = fretIndex == 0 && chord.firstFret == 1;
      canvas.drawLine(
        Offset(left, y),
        Offset(right, y),
        Paint()
          ..color = lineColor.withValues(alpha: isNut ? 1 : 0.56)
          ..strokeWidth = isNut ? 4 : 1.2,
      );
    }

    for (var fretNumber = 0; fretNumber < 5; fretNumber++) {
      _drawText(
        canvas,
        (chord.firstFret + fretNumber).toString(),
        Offset(left - 16, top + (fretNumber + 0.5) * fretGap),
        9,
        Colors.white38,
      );
    }

    for (var stringIndex = 0; stringIndex < 6; stringIndex++) {
      final x = left + stringIndex * stringGap;
      final fret = chord.frets[stringIndex];

      if (fret == -1) {
        _drawText(canvas, '×', Offset(x, top - 15), 16, mutedColor);
      } else if (fret == 0) {
        canvas.drawCircle(
          Offset(x, top - 13),
          5.5,
          Paint()
            ..color = lineColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      }
    }

    final barre = chord.barre;
    if (barre != null) {
      final y = top + (barre.fret - chord.firstFret + 0.5) * fretGap;
      final startX = left + barre.startString * stringGap;
      final endX = left + barre.endString * stringGap;
      final radius = size.width < 190 ? 7.0 : 9.0;
      canvas.drawLine(
        Offset(startX, y),
        Offset(endX, y),
        Paint()
          ..color = accent
          ..strokeWidth = radius * 2
          ..strokeCap = StrokeCap.round,
      );
      _drawText(
        canvas,
        barre.finger.toString(),
        Offset((startX + endX) / 2, y),
        radius * 1.25,
        const Color(0xFF171827),
      );
    }

    for (var stringIndex = 0; stringIndex < 6; stringIndex++) {
      final fret = chord.frets[stringIndex];
      final finger = chord.fingers[stringIndex];
      if (fret <= 0 || finger <= 0) continue;

      final barre = chord.barre;
      final coveredByBarre = barre != null &&
          fret == barre.fret &&
          stringIndex >= barre.startString &&
          stringIndex <= barre.endString;
      if (coveredByBarre) continue;

      final x = left + stringIndex * stringGap;
      final y = top + (fret - chord.firstFret + 0.5) * fretGap;
      final radius = size.width < 190 ? 7.0 : 9.5;
      canvas.drawCircle(Offset(x, y), radius, Paint()..color = accent);
      _drawText(
        canvas,
        finger.toString(),
        Offset(x, y),
        radius * 1.25,
        const Color(0xFF171827),
      );
    }

    const strings = ['E', 'A', 'D', 'G', 'B', 'e'];
    for (var i = 0; i < strings.length; i++) {
      _drawText(
        canvas,
        strings[i],
        Offset(left + i * stringGap, size.height - 4),
        9,
        Colors.white54,
      );
    }
  }

  void _drawText(
    Canvas canvas,
    String value,
    Offset center,
    double fontSize,
    Color color,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: value,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      Offset(
        center.dx - painter.width / 2,
        center.dy - painter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _ChordDiagramPainter oldDelegate) {
    return oldDelegate.chord != chord ||
        oldDelegate.accent != accent ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.mutedColor != mutedColor;
  }
}
