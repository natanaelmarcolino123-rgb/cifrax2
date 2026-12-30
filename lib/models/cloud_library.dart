import 'song.dart';
import 'repertoire.dart';

class CloudLibrary {
  const CloudLibrary({
    required this.customSongs,
    required this.onlineSongs,
    required this.favoriteIds,
    required this.repertoires,
  });

  final List<Song> customSongs;
  final List<Song> onlineSongs;
  final Set<String> favoriteIds;
  final List<Repertoire> repertoires;
}
