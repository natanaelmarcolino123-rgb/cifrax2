import 'package:flutter/material.dart';

import '../models/song.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onNavigate,
    required this.onOpenMetronome,
    required this.onOpenChordLibrary,
    required this.onOpenTuner,
    required this.onCreateSong,
    required this.featuredSongs,
    required this.onOpenSong,
  });

  final ValueChanged<int> onNavigate;
  final VoidCallback onOpenMetronome;
  final VoidCallback onOpenChordLibrary;
  final VoidCallback onOpenTuner;
  final VoidCallback onCreateSong;
  final List<Song> featuredSongs;
  final ValueChanged<Song> onOpenSong;

  @override
  Widget build(BuildContext context) {
    const violet = Color(0xFFA78BFA);
    const cyan = Color(0xFF55D6E8);
    const surface = Color(0xFF171827);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 32),
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: const LinearGradient(
                      colors: [violet, cyan],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Icon(
                    Icons.graphic_eq_rounded,
                    color: Color(0xFF090A12),
                    size: 29,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CifraX',
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.8,
                        ),
                      ),
                      Text(
                        'SEU SOM. SEU REPERTÓRIO.',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 9,
                          letterSpacing: 1.7,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Pesquisar músicas',
                  onPressed: () => onNavigate(1),
                  icon: const Icon(Icons.search_rounded),
                ),
                IconButton(
                  tooltip: 'Perfil',
                  onPressed: () => onNavigate(3),
                  icon: const Icon(Icons.person_outline_rounded),
                ),
              ],
            ),
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(27),
              child: SizedBox(
                height: 242,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      'assets/cifrax_hero.jpg',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: surface,
                        child: const Icon(
                          Icons.music_note_rounded,
                          size: 70,
                          color: violet,
                        ),
                      ),
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0x11090912),
                            Color(0x77090912),
                            Color(0xF2090A12),
                          ],
                          stops: [0.0, 0.45, 1.0],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 20,
                      right: 20,
                      bottom: 18,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: violet.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: violet.withValues(alpha: 0.65),
                              ),
                            ),
                            child: const Text(
                              'TOQUE COM LIBERDADE',
                              style: TextStyle(
                                color: Color(0xFFE5D9FF),
                                fontSize: 9,
                                letterSpacing: 1.25,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(height: 9),
                          const Text(
                            'A música começa\ncom você.',
                            style: TextStyle(
                              fontSize: 30,
                              height: 1.02,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.9,
                            ),
                          ),
                          const SizedBox(height: 7),
                          const Text(
                            'Cifras, artistas e ferramentas para tocar melhor.',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 15),
            Material(
              color: surface,
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => onNavigate(1),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 17),
                  child: Row(
                    children: [
                      Icon(Icons.search_rounded, color: cyan, size: 25),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Buscar música, artista ou cifra...',
                          style: TextStyle(color: Colors.white60),
                        ),
                      ),
                      Icon(Icons.arrow_forward_rounded, color: violet),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 25),
            const _SectionHeading(
              title: 'Seu kit de músico',
              subtitle: 'Ferramentas essenciais, sempre à mão',
            ),
            const SizedBox(height: 13),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              mainAxisExtent: 104,
              children: [
                _ToolCard(
                  icon: Icons.tune_rounded,
                  title: 'Afinador',
                  subtitle: 'Afine pelo microfone',
                  color: cyan,
                  onTap: onOpenTuner,
                ),
                _ToolCard(
                  icon: Icons.grid_view_rounded,
                  title: 'Biblioteca de acordes',
                  subtitle: 'Diagramas e posições',
                  color: violet,
                  onTap: onOpenChordLibrary,
                ),
                _ToolCard(
                  icon: Icons.av_timer_rounded,
                  title: 'Metrônomo',
                  subtitle: 'Tempo e pulsação',
                  color: const Color(0xFFFFC46B),
                  onTap: onOpenMetronome,
                ),
                _ToolCard(
                  icon: Icons.library_music_rounded,
                  title: 'Minha biblioteca',
                  subtitle: 'Favoritos e repertórios',
                  color: const Color(0xFF6DD9A7),
                  onTap: () => onNavigate(2),
                ),
              ],
            ),
            const SizedBox(height: 27),
            Row(
              children: [
                const Expanded(
                  child: _SectionHeading(
                    title: 'Comece a tocar',
                    subtitle: 'Composições originais do CifraX',
                  ),
                ),
                TextButton(
                  onPressed: () => onNavigate(1),
                  child: const Text('Ver catálogo'),
                ),
              ],
            ),
            const SizedBox(height: 11),
            SizedBox(
              height: 144,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: featuredSongs.take(8).length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final song = featuredSongs[index];
                  return _SongCard(
                    song: song,
                    onTap: () => onOpenSong(song),
                  );
                },
              ),
            ),
            const SizedBox(height: 25),
            Material(
              color: const Color(0xFF211C35),
              borderRadius: BorderRadius.circular(21),
              child: InkWell(
                borderRadius: BorderRadius.circular(21),
                onTap: onCreateSong,
                child: Padding(
                  padding: const EdgeInsets.all(17),
                  child: Row(
                    children: [
                      Container(
                        width: 45,
                        height: 45,
                        decoration: BoxDecoration(
                          color: violet.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.edit_note_rounded,
                          color: violet,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 13),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Monte sua própria cifra',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Adicione letra, acordes e seu tom favorito.',
                              style: TextStyle(
                                color: Colors.white60,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, color: cyan),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Center(
              child: Text(
                'CONTEÚDO ORIGINAL, AUTORIZADO E FEITO PARA TOCAR',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white30,
                  fontSize: 8,
                  letterSpacing: 1.25,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.35,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.white54, fontSize: 11),
          ),
        ],
      );
}

class _ToolCard extends StatelessWidget {
  const _ToolCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: const Color(0xFF171827),
        borderRadius: BorderRadius.circular(19),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(19),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 39,
                  height: 39,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 9,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _SongCard extends StatelessWidget {
  const _SongCard({required this.song, required this.onTap});

  final Song song;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 174,
        child: Material(
          color: const Color(0xFF171827),
          borderRadius: BorderRadius.circular(19),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(19),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.music_note_rounded,
                    size: 23,
                    color: Color(0xFF55D6E8),
                  ),
                  const Spacer(),
                  Text(
                    song.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    song.artist + ' • Tom ' + song.key,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 9,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
