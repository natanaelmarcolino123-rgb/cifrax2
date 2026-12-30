import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onNavigate});

  final ValueChanged<int> onNavigate;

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
            tooltip: 'Pesquisar músicas',
            onPressed: () => onNavigate(1),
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
              style: TextStyle(color: Colors.white.withOpacity(0.68)),
            ),
            const SizedBox(height: 28),
            _QuickAction(
              icon: Icons.search_rounded,
              title: 'Buscar músicas',
              subtitle: 'Encontre cifras por música ou artista',
              onTap: () => onNavigate(1),
            ),
            const SizedBox(height: 12),
            _QuickAction(
              icon: Icons.library_music_outlined,
              title: 'Minha biblioteca',
              subtitle: 'Acesse suas músicas favoritas',
              onTap: () => onNavigate(2),
            ),
            const SizedBox(height: 28),
            const Text(
              'Comece por aqui',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            const Card(
              color: Color(0xFF1A2028),
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.tips_and_updates_outlined, color: Color(0xFF55D6E8), size: 28),
                    SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'Abra uma cifra para ajustar o tom, escolher o capotraste e ativar a rolagem automática.',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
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
        leading: Icon(
          icon,
          color: Theme.of(context).colorScheme.primary,
          size: 28,
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
