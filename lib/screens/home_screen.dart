import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'CifraX',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.3),
        ),
        actions: [
          IconButton(
            tooltip: 'Pesquisar',
            onPressed: () {},
            icon: const Icon(Icons.search),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            const Text(
              'Toque sua próxima música.',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Cifras, acordes e repertórios em um só lugar.',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.68)),
            ),
            const SizedBox(height: 28),
            _QuickAction(
              icon: Icons.search_rounded,
              title: 'Buscar músicas',
              subtitle: 'Encontre cifras por música ou artista',
              onTap: () {},
            ),
            const SizedBox(height: 12),
            _QuickAction(
              icon: Icons.library_music_outlined,
              title: 'Meus repertórios',
              subtitle: 'Organize as músicas que está aprendendo',
              onTap: () {},
            ),
            const SizedBox(height: 12),
            _QuickAction(
              icon: Icons.favorite_border_rounded,
              title: 'Favoritas',
              subtitle: 'Acesse suas cifras salvas',
              onTap: () {},
            ),
            const SizedBox(height: 28),
            const Text(
              'Ferramentas',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: const [
                _ToolChip(icon: Icons.tune, label: 'Afinador'),
                _ToolChip(icon: Icons.timer_outlined, label: 'Metrônomo'),
                _ToolChip(icon: Icons.music_note, label: 'Acordes'),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Início'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Buscar'),
          NavigationDestination(icon: Icon(Icons.library_music_outlined), label: 'Repertórios'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Perfil'),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF1A2028),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary, size: 28),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

class _ToolChip extends StatelessWidget {
  const _ToolChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      onPressed: () {},
    );
  }
}
