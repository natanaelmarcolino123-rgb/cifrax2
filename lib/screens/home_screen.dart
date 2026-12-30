import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onNavigate,
    required this.onOpenMetronome,
    required this.onOpenChordLibrary,
  });

  final ValueChanged<int> onNavigate;
  final VoidCallback onOpenMetronome;
  final VoidCallback onOpenChordLibrary;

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
              style: TextStyle(color: Colors.white.withValues(alpha: 0.68)),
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
              subtitle: 'Acesse favoritas e repertórios',
              onTap: () => onNavigate(2),
            ),
            const SizedBox(height: 28),
            const Text(
              'Ferramentas para tocar',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            _QuickAction(
              icon: Icons.timer_outlined,
              title: 'Metrônomo',
              subtitle: 'Marque o tempo e ajuste o BPM',
              onTap: onOpenMetronome,
            ),
            const SizedBox(height: 12),
            _QuickAction(
              icon: Icons.piano_outlined,
              title: 'Biblioteca de acordes',
              subtitle: 'Consulte diagramas dos acordes mais usados',
              onTap: onOpenChordLibrary,
            ),
            const SizedBox(height: 12),
            const Card(
              color: Color(0xFF1A2028),
              child: ListTile(
                leading: Icon(Icons.tune, color: Color(0xFF55D6E8)),
                title: Text('Afinador'),
                subtitle: Text('O afinador pelo microfone será adicionado em uma próxima versão.'),
                enabled: false,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Dica',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              'Abra uma cifra para mudar o tom, escolher o capotraste e ativar a rolagem automática.',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.68)),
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
