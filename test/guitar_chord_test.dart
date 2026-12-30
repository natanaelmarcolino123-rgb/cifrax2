import 'package:flutter_test/flutter_test.dart';
import 'package:cifrax/data/guitar_chords.dart';

void main() {
  group('Biblioteca de acordes', () {
    test('todos os diagramas têm seis cordas e seis indicações de dedo', () {
      expect(guitarChords.length, greaterThanOrEqualTo(20));
      for (final chord in guitarChords) {
        expect(chord.frets.length, 6, reason: chord.name);
        expect(chord.fingers.length, 6, reason: chord.name);
        expect(chord.steps, isNotEmpty, reason: chord.name);
        expect(chord.frets.every((fret) => fret >= -1), isTrue);
        expect(
          chord.fingers.every((finger) => finger >= 0 && finger <= 4),
          isTrue,
        );
      }
    });

    test('Cadd9 usa médio em D2, anelar em A3 e mindinho em B3', () {
      final chord = guitarChords.firstWhere((item) => item.name == 'Cadd9');
      expect(chord.frets, [-1, 3, 2, 0, 3, 0]);
      expect(chord.fingers, [0, 3, 2, 0, 4, 0]);
      expect(chord.steps[0], contains('médio'));
      expect(chord.steps[1], contains('anelar'));
      expect(chord.steps[2], contains('mindinho'));
    });

    test('F representa a pestana completa', () {
      final chord = guitarChords.firstWhere((item) => item.name == 'F');
      expect(chord.barre, isNotNull);
      expect(chord.barre!.fret, 1);
      expect(chord.barre!.startString, 0);
      expect(chord.barre!.endString, 5);
      expect(chord.stringInstruction(0), 'Casa 1 • pestana');
      expect(chord.stringInstruction(5), 'Casa 1 • pestana');
    });

    test('Bm e Dm7 usam pestanas parciais', () {
      final bm = guitarChords.firstWhere((item) => item.name == 'Bm');
      final dm7 = guitarChords.firstWhere((item) => item.name == 'Dm7');
      expect(bm.barre!.startString, 1);
      expect(bm.barre!.endString, 5);
      expect(dm7.barre!.startString, 4);
      expect(dm7.barre!.endString, 5);
    });
  });
}
