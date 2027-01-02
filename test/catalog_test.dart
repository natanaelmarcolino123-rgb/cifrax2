import 'package:flutter_test/flutter_test.dart';
import 'package:cifrax/data/sample_songs.dart';

void main() {
  test('o catálogo original tem várias músicas com cifras completas', () {
    expect(sampleSongs.length, greaterThanOrEqualTo(10));
    expect(sampleSongs.map((song) => song.id).toSet().length, sampleSongs.length);

    for (final song in sampleSongs) {
      expect(song.artist, 'CifraX Original');
      expect(song.title.trim(), isNotEmpty);
      expect(song.content.trim(), isNotEmpty);
      expect(song.hasChordSheet, isTrue);
      expect(song.content, contains('[Intro]'));
      expect(song.content, contains('[Refrão]'));
    }
  });
}
