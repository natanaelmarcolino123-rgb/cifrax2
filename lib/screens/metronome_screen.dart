import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MetronomeScreen extends StatefulWidget {
  const MetronomeScreen({super.key});

  @override
  State<MetronomeScreen> createState() => _MetronomeScreenState();
}

class _MetronomeScreenState extends State<MetronomeScreen> {
  Timer? _timer;
  int _bpm = 90;
  int _beatsPerBar = 4;
  int _currentBeat = 0;
  bool _isRunning = false;

  Duration get _interval =>
      Duration(microseconds: (60000000 / _bpm).round());

  void _beat() {
    if (!mounted) return;
    setState(() => _currentBeat = (_currentBeat % _beatsPerBar) + 1);
    if (_currentBeat == 1) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.selectionClick();
    }
    SystemSound.play(SystemSoundType.click);
  }

  void _start() {
    _timer?.cancel();
    setState(() {
      _isRunning = true;
      _currentBeat = 0;
    });
    _beat();
    _timer = Timer.periodic(_interval, (_) => _beat());
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
    if (mounted) setState(() => _isRunning = false);
  }

  void _changeBpm(double value) {
    setState(() => _bpm = value.round());
    if (_isRunning) _start();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: const Text('Metrônomo')),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        child: Column(
          children: [
            const Text('BATIDAS POR MINUTO',
                style: TextStyle(letterSpacing: 1.4, fontSize: 12)),
            const SizedBox(height: 12),
            Text('$_bpm',
                style: TextStyle(
                    fontSize: 76,
                    fontWeight: FontWeight.bold,
                    color: accent)),
            Slider(
              value: _bpm.toDouble(),
              min: 40,
              max: 240,
              divisions: 200,
              label: '$_bpm BPM',
              onChanged: _changeBpm,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                    onPressed: () => _changeBpm((_bpm - 1).clamp(40, 240).toDouble()),
                    child: const Text('− 1')),
                TextButton(
                    onPressed: () => _changeBpm((_bpm + 1).clamp(40, 240).toDouble()),
                    child: const Text('+ 1')),
              ],
            ),
            const SizedBox(height: 28),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text('TEMPO', style: TextStyle(fontWeight: FontWeight.w600)),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(6, (index) {
                final beats = index + 2;
                return ChoiceChip(
                  label: Text('$beats/4'),
                  selected: _beatsPerBar == beats,
                  onSelected: (_) => setState(() {
                    _beatsPerBar = beats;
                    _currentBeat = 0;
                  }),
                );
              }),
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_beatsPerBar, (index) {
                final active = _isRunning && _currentBeat == index + 1;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 100),
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  width: active ? 22 : 14,
                  height: active ? 22 : 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: active ? accent : Colors.white24,
                  ),
                );
              }),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 58,
              child: FilledButton.icon(
                onPressed: _isRunning ? _stop : _start,
                icon: Icon(_isRunning ? Icons.stop : Icons.play_arrow),
                label: Text(_isRunning ? 'Parar' : 'Iniciar'),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'O metrônomo usa o clique do sistema e vibração do aparelho.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
            ),
          ],
        ),
      ),
    );
  }
}
