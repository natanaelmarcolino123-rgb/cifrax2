import 'package:flutter_test/flutter_test.dart';
import 'package:cifrax/models/song.dart';

void main() {
  test('Song mantém compatibilidade com dados locais antigos', () {
    final song = Song.fromJson({
      'id': 'custom-1',
      'title': 'Minha música',
      'artist': 'Meu repertório',
      'key': 'G',
      'content': 'G  D',
    });

    expect(song.isCustom, isTrue);
    expect(song.isOnline, isFalse);
    expect(song.hasChordSheet, isTrue);
  });

  test('Song preserva metadados online e disponibilidade offline', () {
    const song = Song(
      id: 'b9a10d1e-fff6-4cf3-8d12-2290e9c1b7a0',
      title: 'Canção do catálogo',
      artist: 'Artista',
      key: 'D',
      content: 'D  A\nLetra autorizada',
      isOnline: true,
      hasChordSheet: true,
    );

    final restored = Song.fromJson(song.toJson());

    expect(restored.isOnline, isTrue);
    expect(restored.hasChordSheet, isTrue);
    expect(restored.content, contains('Letra autorizada'));
  });
}
