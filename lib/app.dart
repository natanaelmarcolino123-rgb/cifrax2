import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data/sample_songs.dart';
import 'models/repertoire.dart';
import 'models/song.dart';
import 'screens/account_screen.dart';
import 'screens/chord_library_screen.dart';
import 'screens/create_song_screen.dart';
import 'screens/home_screen.dart';
import 'screens/library_screen.dart';
import 'screens/metronome_screen.dart';
import 'screens/search_screen.dart';
import 'screens/tuner_screen.dart';
import 'screens/song_detail_screen.dart';
import 'services/online_catalog_service.dart';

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
  List<Song> _onlineSongs = <Song>[];
  SharedPreferencesAsync? _preferences;
  Future<void> _saveQueue = Future<void>.value();

  List<Song> get _allSongs => [...sampleSongs, ..._customSongs, ..._onlineSongs];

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

  Future<List<String>> _loadFavorites(SharedPreferencesAsync prefs) async {
    try {
      return await prefs.getStringList('favorite_ids') ?? <String>[];
    } catch (_) {
      return <String>[];
    }
  }

  Future<List<Repertoire>> _loadRepertoires(
    SharedPreferencesAsync prefs,
  ) async {
    try {
      final raw = await prefs.getString('repertoires_json');
      if (raw == null || raw.isEmpty) return <Repertoire>[];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <Repertoire>[];
      final result = <Repertoire>[];
      for (final item in decoded) {
        if (item is! Map) continue;
        final repertoire =
            Repertoire.fromJson(Map<String, dynamic>.from(item));
        if (repertoire.id.isNotEmpty && repertoire.name.trim().isNotEmpty) {
          result.add(repertoire);
        }
      }
      return result;
    } catch (_) {
      return <Repertoire>[];
    }
  }

  Future<List<Song>> _loadCustomSongs(SharedPreferencesAsync prefs) async {
    try {
      final raw = await prefs.getString('custom_songs_json');
      if (raw == null || raw.isEmpty) return <Song>[];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <Song>[];
      final result = <Song>[];
      for (final item in decoded) {
        if (item is! Map) continue;
        final song = Song.fromJson(Map<String, dynamic>.from(item));
        if (song.id.isNotEmpty && song.title.trim().isNotEmpty) {
          result.add(song);
        }
      }
      return result;
    } catch (_) {
      return <Song>[];
    }
  }

  Future<List<Song>> _loadOnlineSongs(SharedPreferencesAsync prefs) async {
    try {
      final raw = await prefs.getString('online_songs_json');
      if (raw == null || raw.isEmpty) return <Song>[];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <Song>[];
      return decoded
          .whereType<Map>()
          .map((item) => Song.fromJson(Map<String, dynamic>.from(item)))
          .where((song) => song.id.isNotEmpty && song.isOnline)
          .toList();
    } catch (_) {
      return <Song>[];
    }
  }

  Future<void> _restoreData() async {
    final prefs = _preferences;
    if (prefs == null) return;

    // Cada conjunto é recuperado de forma independente: um JSON inválido
    // não deve impedir que favoritos ou cifras válidas sejam restaurados.
    final results = await Future.wait<Object>([
      _loadFavorites(prefs),
      _loadRepertoires(prefs),
      _loadCustomSongs(prefs),
      _loadOnlineSongs(prefs),
    ]);

    if (!mounted) return;
    setState(() {
      _favoriteIds
        ..clear()
        ..addAll(results[0] as List<String>);
      _repertoires = results[1] as List<Repertoire>;
      _customSongs = results[2] as List<Song>;
      _onlineSongs = results[3] as List<Song>;
    });
  }

  Future<void> _saveData() {
    final prefs = _preferences;
    if (prefs == null) return Future<void>.value();

    final favorites = _favoriteIds.toList();
    final repertoires =
        _repertoires.map((item) => item.toJson()).toList(growable: false);
    final songs =
        _customSongs.map((item) => item.toJson()).toList(growable: false);
    final onlineSongs =
        _onlineSongs.map((item) => item.toJson()).toList(growable: false);

    _saveQueue = _saveQueue.then((_) async {
      try {
        await prefs.setStringList('favorite_ids', favorites);
      } catch (_) {}
      try {
        await prefs.setString('repertoires_json', jsonEncode(repertoires));
      } catch (_) {}
      try {
        await prefs.setString('custom_songs_json', jsonEncode(songs));
      } catch (_) {}
      try {
        await prefs.setString('online_songs_json', jsonEncode(onlineSongs));
      } catch (_) {}
    });
    return _saveQueue;
  }

  void _cacheOnlineSongs(List<Song> songs) {
    if (songs.isEmpty || !mounted) return;
    final cached = <String, Song>{
      for (final song in _onlineSongs) song.id: song,
      for (final song in songs)
        if (song.isOnline) song.id: song,
    };
    setState(() => _onlineSongs = cached.values.toList(growable: false));
    unawaited(_saveData());
  }

  Future<void> _syncCloudLibrary() async {
    final cloud = await OnlineCatalogService.syncLibrary(
      allSongs: _allSongs,
      customSongs: _customSongs,
      favoriteIds: _favoriteIds,
      repertoires: _repertoires,
    );
    if (!mounted) return;
    setState(() {
      _customSongs = cloud.customSongs;
      _favoriteIds.addAll(cloud.favoriteIds);
      _repertoires = cloud.repertoires;
      final cached = <String, Song>{
        for (final song in _onlineSongs) song.id: song,
        for (final song in cloud.onlineSongs) song.id: song,
      };
      _onlineSongs = cached.values.toList(growable: false);
    });
    await _saveData();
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
    _showMessage('Cifra salva na sua biblioteca.');
  }

  Future<void> _editSong(Song original) async {
    final updated = await _navigatorKey.currentState?.push<Song>(
      MaterialPageRoute<Song>(
        builder: (_) => CreateSongScreen(initialSong: original),
      ),
    );
    if (updated == null || !mounted) return;
    setState(() {
      _customSongs = _customSongs
          .map((song) => song.id == original.id ? updated : song)
          .toList();
    });
    unawaited(_saveData());
    _showMessage('Cifra atualizada.');
  }

  void _deleteSong(Song song) {
    if (!song.isCustom) return;
    setState(() {
      _customSongs = _customSongs.where((item) => item.id != song.id).toList();
      _favoriteIds.remove(song.id);
      _repertoires = _repertoires
          .map((item) => item.copyWith(
                songIds: item.songIds.where((id) => id != song.id).toList(),
              ))
          .toList();
    });
    unawaited(_saveData());
    _showMessage('Cifra excluída.');
  }

  void _showMessage(String message) {
    final context = _navigatorKey.currentContext;
    if (context == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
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

  void _openTuner() {
    _navigatorKey.currentState?.push(
      MaterialPageRoute<void>(builder: (_) => const TunerScreen()),
    );
  }

  void _openSong(Song song) {
    _navigatorKey.currentState?.pushNamed('/song', arguments: song);
  }

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFF090A12);
    const surface = Color(0xFF171827);
    const violet = Color(0xFFA78BFA);
    const cyan = Color(0xFF55D6E8);

    final pages = <Widget>[
      HomeScreen(
        onNavigate: (index) => setState(() => _selectedIndex = index),
        onOpenMetronome: _openMetronome,
        onOpenChordLibrary: _openChordLibrary,
        onOpenTuner: _openTuner,
        onCreateSong: _createSong,
        featuredSongs: _allSongs,
        onOpenSong: _openSong,
      ),
      SearchScreen(
        songs: _allSongs,
        isFavorite: (id) => _favoriteIds.contains(id),
        onFavoriteChanged: _toggleFavorite,
        onCreateSong: _createSong,
        onEditSong: _editSong,
        onDeleteSong: _deleteSong,
        onOnlineResults: _cacheOnlineSongs,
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
      AccountScreen(
        onSyncRequested: _syncCloudLibrary,
        onRecoveryRequested: () {
          if (_selectedIndex != 3) {
            setState(() => _selectedIndex = 3);
          }
        },
      ),
    ];

    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'CifraX',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        colorScheme: const ColorScheme.dark(
          primary: violet,
          secondary: cyan,
          tertiary: Color(0xFFFFC46B),
          surface: surface,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: background,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 19,
            fontWeight: FontWeight.w700,
          ),
        ),
        cardTheme: CardThemeData(
          color: surface,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: Color(0x22A78BFA)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF151624),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0x3355D6E8)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0x3355D6E8)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: cyan, width: 1.5),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: const Color(0xFF11121D),
          indicatorColor: violet.withValues(alpha: 0.22),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return TextStyle(
              color: selected ? violet : Colors.white60,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              fontSize: 11,
            );
          }),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return IconThemeData(
              color: selected ? violet : Colors.white60,
              size: 23,
            );
          }),
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: const Color(0xFF242638),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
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
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Início',
            ),
            NavigationDestination(
              icon: Icon(Icons.search_rounded),
              selectedIcon: Icon(Icons.search_rounded),
              label: 'Buscar',
            ),
            NavigationDestination(
              icon: Icon(Icons.library_music_outlined),
              selectedIcon: Icon(Icons.library_music_rounded),
              label: 'Biblioteca',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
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

