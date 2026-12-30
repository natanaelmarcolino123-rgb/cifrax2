import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onNavigate,
    required this.onOpenMetronome,
    required this.onOpenChordLibrary,
    required this.onCreateSong,
  });

  final ValueChanged<int> onNavigate;
  final VoidCallback onOpenMetronome;
  final VoidCallback onOpenChordLibrary;
  final VoidCallback onCreateSong;

  @override
  Widget build(BuildContext context) {
    const violet = Color(0xFFA78BFA);
    const cyan = Color(0xFF55D6E8);
    const surface = Color(0xFF171827);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: const LinearGradient(
                      colors: [violet, cyan],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Icon(
                    Icons.graphic_eq_rounded,
                    color: Color(0xFF090A12),
                    size: 27,
                  ),
                ),
                const SizedBox(width: 11),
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
                        'TOQUE. EVOLUA. ADORE.',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 9,
                          letterSpacing: 1.8,
                          fontWeight: FontWeight.w700,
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
              borderRadius: BorderRadius.circular(26),
              child: SizedBox(
                height: 238,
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
                            Color(0x22090912),
                            Color(0xAA090A12),
                            Color(0xF2090A12),
                          ],
                          stops: [0.0, 0.52, 1.0],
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
                              'SEU SOM, SUA IDENTIDADE',
                              style: TextStyle(
                                color: Color(0xFFE5D9FF),
                                fontSize: 9,
                                letterSpacing: 1.2,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'A música começa\ncom você.',
                            style: TextStyle(
                              fontSize: 29,
                              height: 1.02,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.8,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Cifras, acordes e repertórios no seu ritmo.',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Material(
              color: const Color(0xFF171827),
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => onNavigate(1),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 17,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.search_rounded, color: cyan, size: 25),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Buscar músicas ou cifras...',
                          style: TextStyle(color: Colors.white60),
                        ),
                      ),
                      Icon(
                        Icons.tune_rounded,
                        color: violet.withValues(alpha: 0.95),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 26),
            const _SectionHeading(
              title: 'Acesso rápido',
              subtitle: 'Tudo o que você precisa para tocar',
            ),
            const SizedBox(height: 13),
            Row(
              children: [
                Expanded(
                  child: _QuickTile(
                    icon: Icons.music_note_rounded,
                    title: 'Músicas',
                    color: cyan,
                    onTap: () => onNavigate(1),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: _QuickTile(
                    icon: Icons.grid_view_rounded,
                    title: 'Acordes',
                    color: violet,
                    onTap: onOpenChordLibrary,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: _QuickTile(
                    icon: Icons.av_timer_rounded,
                    title: 'Metrônomo',
                    color: const Color(0xFFFFC46B),
                    onTap: onOpenMetronome,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: _QuickTile(
                    icon: Icons.library_music_rounded,
                    title: 'Biblioteca',
                    color: const Color(0xFF6DD9A7),
                    onTap: () => onNavigate(2),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Row(
              children: [
                const Expanded(
                  child: _SectionHeading(
                    title: 'Comece a tocar',
                    subtitle: 'Uma sugestão para sua próxima sessão',
                  ),
                ),
                TextButton(
                  onPressed: () => onNavigate(1),
                  child: const Text('Ver todas'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: () => onNavigate(1),
              borderRadius: BorderRadius.circular(22),
              child: Ink(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF292044), Color(0xFF171827)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(color: violet.withValues(alpha: 0.38)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: violet.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(17),
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: violet,
                        size: 34,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Luz no Caminho',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'CifraX Original  •  Tom G',
                            style: TextStyle(
                              color: Colors.white60,
                              fontSize: 11,
                            ),
                          ),
                          SizedBox(height: 9),
                          Text(
                            'G     D     Em     C',
                            style: TextStyle(
                              color: cyan,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: Colors.white70),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 26),
            const _SectionHeading(
              title: 'Ferramentas',
              subtitle: 'Ajuste seu estudo e seu som',
            ),
            const SizedBox(height: 12),
            _ActionRow(
              icon: Icons.edit_note_rounded,
              title: 'Criar minha cifra',
              subtitle: 'Guarde letras e acordes do seu jeito',
              trailing: Icons.add_rounded,
              onTap: onCreateSong,
            ),
            const SizedBox(height: 10),
            _ActionRow(
              icon: Icons.library_music_outlined,
              title: 'Meus repertórios',
              subtitle: 'Organize as músicas dos ensaios',
              trailing: Icons.chevron_right_rounded,
              onTap: () => onNavigate(2),
            ),
            const SizedBox(height: 10),
            _ActionRow(
              icon: Icons.tune_rounded,
              title: 'Biblioteca de acordes',
              subtitle: 'Consulte posições no violão',
              trailing: Icons.chevron_right_rounded,
              onTap: onOpenChordLibrary,
            ),
            const SizedBox(height: 18),
            Center(
              child: Text(
                'FEITO PARA QUEM VIVE A MÚSICA',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.3),
                  fontSize: 9,
                  letterSpacing: 1.7,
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

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: const Color(0xFF171827),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 3),
            child: Column(
              children: [
                Icon(icon, color: color, size: 25),
                const SizedBox(height: 9),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final IconData trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: const Color(0xFF171827),
        borderRadius: BorderRadius.circular(17),
        child: ListTile(
          onTap: onTap,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 5,
          ),
          leading: Icon(icon, color: const Color(0xFFA78BFA), size: 25),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
          subtitle: Text(
            subtitle,
            style: const TextStyle(color: Colors.white54, fontSize: 10),
          ),
          trailing: Icon(trailing, color: const Color(0xFF55D6E8)),
        ),
      );
}
