import 'package:flutter/material.dart';
import 'data/sample_songs.dart';
import 'models/song.dart';
import 'screens/home_screen.dart';
import 'screens/library_screen.dart';
import 'screens/search_screen.dart';
import 'screens/song_detail_screen.dart';

class CifraXApp extends StatefulWidget {
  const CifraXApp({super.key});

  @override
  State<CifraXApp> createState() => _CifraXAppState();
}

class _CifraXAppState extends State<CifraXApp> {
  int _selectedIndex = 0;
  final Set<String> _favoriteIds = <String>{};

  List<Song> get _favorites =>
      sampleSongs.where((song) => _favoriteIds.contains(song.id)).toList();

  void _toggleFavorite(Song song) {
    setState(() {
      if (!_favoriteIds.add(song.id)) {
        _favoriteIds.remove(song.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFF101318);
    const surface = Color(0xFF1A2028);
    const accent = Color(0xFF55D6E8);

    final pages = <Widget>[
      HomeScreen(onNavigate: (index) => setState(() => _selectedIndex = index)),
      SearchScreen(
        isFavorite: (id) => _favoriteIds.contains(id),
        onFavoriteChanged: _toggleFavorite,
      ),
      LibraryScreen(
        favorites: _favorites,
        onFavoriteChanged: _toggleFavorite,
      ),
      const _ProfileScreen(),
    ];

    return MaterialApp(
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
            'Seu espaço no CifraX.\n\nConfigurações e sincronização serão adicionadas nas próximas etapas.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
