import 'package:flutter_test/flutter_test.dart';
import 'package:cifrax/data/sample_songs.dart';

void main() {
  test('não apresenta composições fictícias no catálogo inicial', () {
    expect(sampleSongs, isEmpty);
  });
}
