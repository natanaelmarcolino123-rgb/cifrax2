import 'package:flutter_test/flutter_test.dart';
import 'package:cifrax/models/music_metadata.dart';

void main() {
  group('MusicArtist', () {
    test('lê os metadados e cria uma fonte pelo identificador', () {
      final artist = MusicArtist.fromJson({
        'id': 'artist-id',
        'name': 'Cantor Exemplo',
        'type': 'Person',
        'country': 'BR',
      });

      expect(artist.name, 'Cantor Exemplo');
      expect(artist.country, 'BR');
      expect(artist.sourceUri.toString(),
          'https://musicbrainz.org/artist/artist-id');
    });
  });

  group('MusicRecording', () {
    test('combina créditos, álbum e data', () {
      final recording = MusicRecording.fromJson({
        'id': 'recording-id',
        'title': 'Canção Exemplo',
        'first-release-date': '2024-05-01',
        'artist-credit': [
          {
            'name': 'Artista Um',
            'artist': {'name': 'Artista Um'},
            'joinphrase': ' feat. ',
          },
          {
            'name': 'Artista Dois',
            'artist': {'name': 'Artista Dois'},
            'joinphrase': '',
          },
        ],
        'releases': [
          {'title': 'Álbum Exemplo'}
        ],
      });

      expect(recording.title, 'Canção Exemplo');
      expect(recording.artist, 'Artista Um feat. Artista Dois');
      expect(recording.releaseTitle, 'Álbum Exemplo');
      expect(recording.releaseDate, '2024-05-01');
      expect(recording.sourceUri.toString(),
          'https://musicbrainz.org/recording/recording-id');
    });

    test('tolera créditos ausentes ou malformados', () {
      final recording = MusicRecording.fromJson({
        'id': 'recording-id',
        'title': 'Sem crédito',
        'artist-credit': 'unexpected',
      });

      expect(recording.artist, isEmpty);
    });
  });
}
