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
  final Stopwatch _clock = Stopwatch();
  final List<DateTime> _tapTimes = <DateTime>[];
  Duration? _nextBeatAt;

  int _bpm = 90;
  int _beatsPerBar = 4;
  int _currentBeat = 0;
  bool _isRunning = false;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;

  Duration get _interval =>
      Duration(microseconds: (60000000 / _bpm).round());

  void _fireBeat() {
    if (!mounted || !_isRunning) return;
    setState(() => _currentBeat = (_currentBeat % _beatsPerBar) + 1);

    if (_vibrationEnabled) {
      if (_currentBeat == 1) {
        unawaited(HapticFeedback.mediumImpact());
      } else {
        unawaited(HapticFeedback.selectionClick());
      }
    }
    if (_soundEnabled) {
      unawaited(SystemSound.play(SystemSoundType.click));
    }
  }

  void _scheduleNextBeat() {
    if (!_isRunning || _nextBeatAt == null) return;
    final remaining = _nextBeatAt! - _clock.elapsed;
    _timer?.cancel();
    _timer = Timer(
      remaining.isNegative ? Duration.zero : remaining,
      () {
        if (!_isRunning || !mounted || _nextBeatAt == null) return;
        _fireBeat();
        _nextBeatAt = _nextBeatAt! + _interval;

        // Se a interface sofreu uma pausa, pula pulsos atrasados em vez
        // de dispará-los todos juntos.
        while (_nextBeatAt! <= _clock.elapsed) {
          _nextBeatAt = _nextBeatAt! + _interval;
        }
        _scheduleNextBeat();
      },
    );
  }

  void _start() {
    _timer?.cancel();
    _clock
      ..reset()
      ..start();
    setState(() {
      _isRunning = true;
      _currentBeat = 0;
    });
    _fireBeat();
    _nextBeatAt = _interval;
    _scheduleNextBeat();
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
    _nextBeatAt = null;
    _clock.stop();
    if (mounted) {
      setState(() {
        _isRunning = false;
        _currentBeat = 0;
      });
    }
  }

  void _changeBpm(int value) {
    final next = value.clamp(40, 240).toInt();
    setState(() => _bpm = next);
    if (_isRunning) {
      _nextBeatAt = _clock.elapsed + _interval;
      _scheduleNextBeat();
    }
  }

  void _registerTap() {
    final now = DateTime.now();
    if (_tapTimes.isNotEmpty &&
        now.difference(_tapTimes.last) > const Duration(seconds: 2)) {
      _tapTimes.clear();
    }
    _tapTimes.add(now);
    if (_tapTimes.length > 5) _tapTimes.removeAt(0);

    if (_tapTimes.length < 2) {
      setState(() {});
      return;
    }

    var totalMilliseconds = 0;
    for (var i = 1; i < _tapTimes.length; i++) {
      totalMilliseconds +=
          _tapTimes[i].difference(_tapTimes[i - 1]).inMilliseconds;
    }
    final intervals = _tapTimes.length - 1;
    final average = totalMilliseconds / intervals;
    if (average <= 0) return;
    _changeBpm((60000 / average).round());
  }

  void _changeBeatsPerBar(int beats) {
    setState(() {
      _beatsPerBar = beats;
      _currentBeat = 0;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _clock.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: const Text('Metrônomo')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 28),
        children: [
          Center(
            child: Column(
              children: [
                const Text(
                  'BATIDAS POR MINUTO',
                  style: TextStyle(
                    letterSpacing: 1.4,
                    fontSize: 11,
                    color: Colors.white60,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  _bpm.toString(),
                  style: TextStyle(
                    fontSize: 76,
                    height: 1.0,
                    fontWeight: FontWeight.w900,
                    color: accent,
                  ),
                ),
                const Text(
                  'BPM',
                  style: TextStyle(
                    color: Colors.white54,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Slider(
            value: _bpm.toDouble(),
            min: 40,
            max: 240,
            divisions: 200,
            label: _bpm.toString() + ' BPM',
            onChanged: (value) => _changeBpm(value.round()),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton.icon(
                onPressed: () => _changeBpm(_bpm - 1),
                icon: const Icon(Icons.remove),
                label: const Text('1 BPM'),
              ),
              TextButton.icon(
                onPressed: () => _changeBpm(_bpm + 1),
                icon: const Icon(Icons.add),
                label: const Text('1 BPM'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: [
              for (final tempo in [60, 80, 100, 120, 140, 160])
                ActionChip(
                  label: Text(tempo.toString()),
                  onPressed: () => _changeBpm(tempo),
                  backgroundColor: _bpm == tempo
                      ? accent.withValues(alpha: 0.22)
                      : const Color(0xFF171827),
                ),
            ],
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF171827),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: accent.withValues(alpha: 0.24)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'COMPASSO',
                  style: TextStyle(
                    color: Colors.white60,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.3,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var beats = 2; beats <= 7; beats++)
                      ChoiceChip(
                        label: Text('$beats/4'),
                        selected: _beatsPerBar == beats,
                        onSelected: (_) => _changeBeatsPerBar(beats),
                      ),
                  ],
                ),
                const SizedBox(height: 19),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var index = 0; index < _beatsPerBar; index++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 100),
                        margin: const EdgeInsets.symmetric(horizontal: 7),
                        width: _isRunning && _currentBeat == index + 1 ? 23 : 15,
                        height: _isRunning && _currentBeat == index + 1 ? 23 : 15,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _isRunning && _currentBeat == index + 1
                              ? accent
                              : Colors.white24,
                          boxShadow: _isRunning && _currentBeat == index + 1
                              ? [
                                  BoxShadow(
                                    color: accent.withValues(alpha: 0.38),
                                    blurRadius: 12,
                                  ),
                                ]
                              : null,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Center(
                  child: Text(
                    _isRunning
                        ? 'Tempo ' + _currentBeat.toString() + ' de ' + _beatsPerBar.toString()
                        : 'Pronto para começar',
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: _registerTap,
            icon: const Icon(Icons.touch_app_rounded),
            label: Text(
              _tapTimes.length < 2
                  ? 'Marcar tempo tocando aqui'
                  : 'Marque mais vezes para calcular o BPM',
            ),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF171827),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  value: _soundEnabled,
                  onChanged: (value) => setState(() => _soundEnabled = value),
                  title: const Text('Som do metrônomo'),
                  secondary: const Icon(Icons.volume_up_outlined),
                  dense: true,
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                SwitchListTile(
                  value: _vibrationEnabled,
                  onChanged: (value) =>
                      setState(() => _vibrationEnabled = value),
                  title: const Text('Vibração'),
                  secondary: const Icon(Icons.vibration_rounded),
                  dense: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 58,
            child: FilledButton.icon(
              onPressed: _isRunning ? _stop : _start,
              icon: Icon(_isRunning ? Icons.stop_rounded : Icons.play_arrow_rounded),
              label: Text(_isRunning ? 'Parar metrônomo' : 'Iniciar metrônomo'),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'O som usa o clique do sistema do aparelho. A resposta pode variar conforme o modelo e as configurações de áudio.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white54,
              fontSize: 11,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
