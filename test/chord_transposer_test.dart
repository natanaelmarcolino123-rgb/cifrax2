import 'package:flutter_test/flutter_test.dart';
import 'package:cifrax/services/chord_transposer.dart';

void main() {
  group('ChordTransposer', () {
    test('transpõe acordes com extensão e baixo invertido', () {
      expect(ChordTransposer.transposeChord('B(add11)', 1), 'C(add11)');
      expect(ChordTransposer.transposeChord('G/B', 1), 'G#/C');
      expect(ChordTransposer.transposeChord('C#m7(9)', 2), 'D#m7(9)');
    });

    test('preserva os espaços de alinhamento e não altera a letra', () {
      const source =
          '[Intro] B(add11)  G/B\nG                 D\nA palavra G continua na letra.';
      const expected =
          '[Intro] C(add11)  G#/C\nG#                 D#\nA palavra G continua na letra.';
      expect(ChordTransposer.transposeText(source, 1), expected);
    });

    test('aceita tons abaixo do original e acidentes equivalentes', () {
      expect(ChordTransposer.transposeChord('G', -2), 'F');
      expect(ChordTransposer.transposeChord('Bb', 2), 'C');
      expect(ChordTransposer.transposeChord('Dbm', 1), 'Dm');
    });

    test('não tenta transpor palavras nem linhas de letra', () {
      const source = 'A música fala de G e de D.\nG  D  Em  C';
      const expected = 'A música fala de G e de D.\nA  E  F#m  D';
      expect(ChordTransposer.transposeText(source, 2), expected);
    });

    test('reconhece acordes válidos e rejeita palavras', () {
      expect(ChordTransposer.isChordToken('B(add11)'), isTrue);
      expect(ChordTransposer.isChordToken('G/B'), isTrue);
      expect(ChordTransposer.isChordToken('C#m7(9)'), isTrue);
      expect(ChordTransposer.isChordToken('caminho'), isFalse);
    });
  });
}
