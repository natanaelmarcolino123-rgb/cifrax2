import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

class CifraXApp extends StatelessWidget {
  const CifraXApp({super.key});

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFF101318);
    const surface = Color(0xFF1A2028);
    const accent = Color(0xFF55D6E8);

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
      home: const HomeScreen(),
    );
  }
}
