import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data/sample_songs.dart';
import 'models/repertoire.dart';
import 'models/song.dart';
import 'screens/chord_library_screen.dart';
import 'screens/create_song_screen.dart';
import 'screens/home_screen.dart';
import 'screens/library_screen.dart';
import 'screens/metronome_screen.dart';
import 'screens/search_screen.dart';
import 'screens/song_detail_screen.dart';

class CifraXApp extends StatefulWidget {
  const CifraXApp({super.key, this.enablePersistence = true});

  final bool enablePersistence;

  @override
  State<CifraXApp> createState() => _CifraXAppState();
}

class _CifraXAppState extends State<CifraXApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  int _selectedIndex = 0;
  final Set<String> _favoriteIds = <String>{};
  List<Repertoire> _repertoires = <Repertoire>[];
  List<Song> _customSongs = <Song>[];
  SharedPreferencesAsync? _preferences;

  List<Song> get _allSongs => [...sampleSongs, ..._customSongs];

  List<Song> get _favorites =>
      _allSongs.where((song) => _favoriteIds.contains(song.id)).toList();

  @override
  void initState() {
    super.initState();
    if (widget.enablePersistence) {
      _preferences = SharedPreferencesAsync();
      unawaited(_restoreData());
    }
  }

  Future<void> _restoreData() async {
    try {
      final prefs = _preferences;
      if (prefs == null) return;
      final savedFavorites =
          await prefs.getStringList('favorite_ids') ?? <String>[];
      final rawRepertoires = await prefs.getString('repertoires_json');
      final rawCustomSongs = await prefs.getString('custom_songs_json');

      var savedRepertoires = <Repertoire>[];
      if (rawRepertoires != null && rawRepertoires.isNotEmpty) {
        final decoded = jsonDecode(rawRepertoires);
        if (decoded is List) {
          savedRepertoires = decoded
              .whereType<Map>()
              .map((item) =>
                  Repertoire.fromJson(Map<String, dynamic>.from(item)))
              .toList();
        }
      }

      var savedCustomSongs = <Song>[];
      if (rawCustomSongs != null && rawCustomSongs.isNotEmpty) {
        final decoded = jsonDecode(rawCustomSongs);
        if (decoded is List) {
          savedCustomSongs = decoded
              .whereType<Map>()
              .map((item) => Song.fromJson(Map<String, dynamic>.from(item)))
              .toList();
        }
      }

      if (!mounted) return;
      setState(() {
        _favoriteIds
          ..clear()
          ..addAll(savedFavorites);
        _repertoires = savedRepertoires;
        _customSongs = savedCustomSongs;
      });
    } catch (_) {
      // A falha de leitura não impede a abertura do aplicativo.
    }
  }

  Future<void> _saveData() async {
    try {
      final prefs = _preferences;
      if (prefs == null) return;
      await prefs.setStringList('favorite_ids', _favoriteIds.toList());
      await prefs.setString(
        'repertoires_json',
        jsonEncode(_repertoires.map((item) => item.toJson()).toList()),
      );
      await prefs.setString(
        'custom_songs_json',
        jsonEncode(_customSongs.map((song) => song.toJson()).toList()),
      );
    } catch (_) {
      // A interface continua utilizável mesmo se o armazenamento falhar.
    }
  }

  void _toggleFavorite(Song song) {
    setState(() {
      if (!_favoriteIds.add(song.id)) {
        _favoriteIds.remove(song.id);
      }
    });
    unawaited(_saveData());
  }

  Future<void> _createSong() async {
    final song = await _navigatorKey.currentState?.push<Song>(
      MaterialPageRoute<Song>(
        builder: (_) => const CreateSongScreen(),
      ),
    );
    if (song == null || !mounted) return;
    setState(() => _customSongs = [..._customSongs, song]);
    unawaited(_saveData());
    setState(() => _selectedIndex = 1);
    ScaffoldMessenger.of(_navigatorKey.currentContext!).showSnackBar(
      const SnackBar(content: Text('Cifra salva na sua biblioteca.')),
    );
  }

  void _createRepertoire(String name) {
    setState(() {
      _repertoires = [
        ..._repertoires,
        Repertoire(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          name: name,
          songIds: const <String>[],
        ),
      ];
    });
    unawaited(_saveData());
  }

  void _addSongToRepertoire(String repertoireId, String songId) {
    setState(() {
      _repertoires = _repertoires.map((repertoire) {
        if (repertoire.id != repertoireId ||
            repertoire.songIds.contains(songId)) {
          return repertoire;
        }
        return repertoire.copyWith(songIds: [...repertoire.songIds, songId]);
      }).toList();
    });
    unawaited(_saveData());
  }

  void _removeSongFromRepertoire(String repertoireId, String songId) {
    setState(() {
      _repertoires = _repertoires.map((repertoire) {
        if (repertoire.id != repertoireId) return repertoire;
        return repertoire.copyWith(
          songIds: repertoire.songIds.where((id) => id != songId).toList(),
        );
      }).toList();
    });
    unawaited(_saveData());
  }

  void _openMetronome() {
    _navigatorKey.currentState?.push(
      MaterialPageRoute<void>(builder: (_) => const MetronomeScreen()),
    );
  }

  void _openChordLibrary() {
    _navigatorKey.currentState?.push(
      MaterialPageRoute<void>(builder: (_) => const ChordLibraryScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFF101318);
    const surface = Color(0xFF1A2028);
    const accent = Color(0xFF55D6E8);

    final pages = <Widget>[
      HomeScreen(
        onNavigate: (index) => setState(() => _selectedIndex = index),
        onOpenMetronome: _openMetronome,
        onOpenChordLibrary: _openChordLibrary,
      ),
      SearchScreen(
        songs: _allSongs,
        isFavorite: (id) => _favoriteIds.contains(id),
        onFavoriteChanged: _toggleFavorite,
        onCreateSong: _createSong,
      ),
      LibraryScreen(
        allSongs: _allSongs,
        favorites: _favorites,
        repertoires: _repertoires,
        onFavoriteChanged: _toggleFavorite,
        onCreateRepertoire: _createRepertoire,
        onAddSongToRepertoire: _addSongToRepertoire,
        onRemoveSongFromRepertoire: _removeSongFromRepertoire,
      ),
      const _ProfileScreen(),
    ];

    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'CifraX',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        colorScheme: const ColorScheme.dark(
          primary: accent,
          secondary: accent,
          surface: surface,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: background,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
        ),
        useMaterial3: true,
      ),
      home: Scaffold(
        body: IndexedStack(index: _selectedIndex, children: pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) =>
              setState(() => _selectedIndex = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Início',
            ),
            NavigationDestination(
              icon: Icon(Icons.search),
              label: 'Buscar',
            ),
            NavigationDestination(
              icon: Icon(Icons.library_music_outlined),
              selectedIcon: Icon(Icons.library_music),
              label: 'Biblioteca',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              label: 'Perfil',
            ),
          ],
        ),
      ),
      onGenerateRoute: (settings) {
        if (settings.name == '/song' && settings.arguments is Song) {
          final song = settings.arguments! as Song;
          return MaterialPageRoute<void>(
            builder: (_) => SongDetailScreen(
              song: song,
              isFavorite: _favoriteIds.contains(song.id),
              onFavoriteChanged: (_) => _toggleFavorite(song),
            ),
          );
        }
        return null;
      },
    );
  }
}

class _ProfileScreen extends StatelessWidget {
  const _ProfileScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Seu espaço no CifraX.\n\nMais configurações serão adicionadas nas próximas versões.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
