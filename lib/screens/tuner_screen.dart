import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pitch_kit/pitch_kit.dart';

enum TunerInstrument { guitar, ukulele, bass }

class TunerScreen extends StatefulWidget {
  const TunerScreen({super.key});

  @override
  State<TunerScreen> createState() => _TunerScreenState();
}

class _TunerScreenState extends State<TunerScreen> {
  TunerInstrument _instrument = TunerInstrument.guitar;
  String _note = '—';
  String _status = 'Toque uma corda para começar.';
  double? _frequency;
  double _cents = 0;
  String? _detectedChord;
  String? _error;

  InstrumentProfile get _profile => switch (_instrument) {
        TunerInstrument.guitar => InstrumentProfile.guitar,
        TunerInstrument.ukulele => InstrumentProfile.ukulele,
        TunerInstrument.bass => InstrumentProfile.bass,
      };

  String? get _closestString {
    final frequency = _frequency;
    if (frequency == null || frequency <= 0) return null;

    OpenString? nearest;
    var nearestCents = double.infinity;
    for (final openString in _profile.openStrings) {
      final difference = (1200 * math.log(frequency / openString.frequency) /
              math.ln2)
          .abs();
      if (difference < nearestCents) {
        nearest = openString;
        nearestCents = difference;
      }
    }
    return nearestCents <= 650 ? nearest?.name : null;
  }

  void _handleResult(TuningResult result) {
    if (!mounted) return;
    if (result is NoteTuningResult) {
      setState(() {
        _note = result.name;
        _frequency = result.freq;
        _cents = result.cents.clamp(-50, 50).toDouble();
        _detectedChord = null;
        _error = null;
        if (_cents.abs() <= 5) {
          _status = 'Afinado';
        } else if (_cents < 0) {
          _status = 'Aperte a corda: a nota está baixa.';
        } else {
          _status = 'Afrouxe a corda: a nota está alta.';
        }
      });
      return;
    }

    if (result is ChordTuningResult) {
      setState(() {
        _note = result.name;
        _frequency = null;
        _cents = 0;
        _detectedChord = result.name;
        _status = 'Acorde detectado';
        _error = null;
      });
      return;
    }

    setState(() {
      _note = '—';
      _frequency = null;
      _cents = 0;
      _detectedChord = null;
      _status = 'Toque uma corda para começar.';
    });
  }

  void _handleError(Object error) {
    if (!mounted) return;
    setState(() {
      _error = 'Não foi possível usar o microfone. Feche outros apps de áudio e tente novamente.';
      _frequency = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    const cyan = Color(0xFF55D6E8);
    const violet = Color(0xFFA78BFA);
    final inTune = _frequency != null && _cents.abs() <= 5;
    final statusColor = _error != null
        ? const Color(0xFFFF8D8D)
        : inTune
            ? const Color(0xFF6DD9A7)
            : cyan;

    return PitchKitListener(
      key: ValueKey<TunerInstrument>(_instrument),
      profile: _profile,
      titleText: 'Permissão do microfone',
      rationaleText:
          'O CifraX precisa do microfone para reconhecer a nota do instrumento. O áudio é analisado no aparelho e não é enviado para um servidor.',
      permanentlyDeniedText:
          'O acesso ao microfone está bloqueado. Ative a permissão nas configurações do Android para usar o afinador.',
      allowText: 'Permitir',
      openSettingsText: 'Abrir configurações',
      dismissText: 'Agora não',
      onResult: _handleResult,
      onError: _handleError,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Afinador'),
          actions: [
            IconButton(
              tooltip: 'Informações sobre o afinador',
              icon: const Icon(Icons.info_outline_rounded),
              onPressed: () => showDialog<void>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Afinador CifraX'),
                  content: const Text(
                    'O afinador usa o microfone enquanto esta tela estiver aberta. O áudio não é gravado nem enviado pela função de afinação.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Entendi'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
            children: [
              const Text(
                'AFINAÇÃO EM TEMPO REAL',
                style: TextStyle(
                  color: cyan,
                  fontSize: 10,
                  letterSpacing: 1.6,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF171827),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<TunerInstrument>(
                    value: _instrument,
                    isExpanded: true,
                    borderRadius: BorderRadius.circular(16),
                    items: TunerInstrument.values
                        .map(
                          (instrument) => DropdownMenuItem(
                            value: instrument,
                            child: Text(switch (instrument) {
                              TunerInstrument.guitar => 'Violão / guitarra',
                              TunerInstrument.ukulele => 'Ukulele',
                              TunerInstrument.bass => 'Baixo',
                            }),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() {
                        _instrument = value;
                        _note = '—';
                        _frequency = null;
                        _cents = 0;
                        _detectedChord = null;
                        _status = 'Toque uma corda para começar.';
                        _error = null;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(25),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF22203A), Color(0xFF151624)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(color: violet.withValues(alpha: 0.28)),
                ),
                child: Column(
                  children: [
                    Text(
                      _detectedChord != null ? 'ACORDE IDENTIFICADO' : 'NOTA DETECTADA',
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 9,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      child: Text(
                        _note,
                        key: ValueKey<String>(_note),
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 58,
                          height: 1.1,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    if (_frequency != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        _frequency!.toStringAsFixed(1) + ' Hz',
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 2),
                    TunerGauge(
                      cents: _cents,
                      active: _frequency != null,
                    ),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('-50¢', style: TextStyle(color: Colors.white38, fontSize: 10)),
                        Text('0¢', style: TextStyle(color: Colors.white60, fontSize: 10)),
                        Text('+50¢', style: TextStyle(color: Colors.white38, fontSize: 10)),
                      ],
                    ),
                    const SizedBox(height: 13),
                    Text(
                      _error ?? _status,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _error != null ? const Color(0xFFFF8D8D) : statusColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (_frequency != null && _closestString != null) ...[
                      const SizedBox(height: 5),
                      Text(
                        'Corda mais próxima: ' + _closestString!,
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'CORDAS DA AFINAÇÃO PADRÃO',
                style: TextStyle(
                  color: cyan,
                  fontSize: 10,
                  letterSpacing: 1.3,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 9,
                runSpacing: 9,
                children: _profile.openStrings.map((openString) {
                  final selected = _closestString == openString.name;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 66,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: selected
                          ? const Color(0xFF1D3B3D)
                          : const Color(0xFF171827),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: selected
                            ? cyan
                            : const Color(0x223E4057),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          openString.name,
                          style: TextStyle(
                            color: selected ? cyan : Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          openString.frequency.toStringAsFixed(1) + ' Hz',
                          style: const TextStyle(
                            color: Colors.white38,
                            fontSize: 8,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color(0xFF171827),
                  borderRadius: BorderRadius.circular(17),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.tips_and_updates_outlined, color: violet),
                    SizedBox(width: 11),
                    Expanded(
                      child: Text(
                        'Toque uma corda por vez e deixe o som sustentar. Em ambientes silenciosos, a leitura tende a ficar mais estável.',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          height: 1.45,
                        ),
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
}

class TunerGauge extends StatelessWidget {
  const TunerGauge({
    super.key,
    required this.cents,
    this.active = true,
  });

  final double cents;
  final bool active;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 162,
        width: double.infinity,
        child: CustomPaint(
          painter: _TunerGaugePainter(cents: cents, active: active),
        ),
      );
}

class _TunerGaugePainter extends CustomPainter {
  const _TunerGaugePainter({required this.cents, required this.active});

  final double cents;
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.91);
    final radius = math.min(size.width * 0.43, size.height * 0.82);
    final arc = Rect.fromCircle(center: center, radius: radius);

    final track = Paint()
      ..color = const Color(0xFF3A3B50)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(arc, math.pi, -math.pi, false, track);

    final tickPaint = Paint()
      ..color = Colors.white54
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var index = 0; index <= 20; index++) {
      final angle = math.pi + (index / 20) * math.pi;
      final major = index % 5 == 0;
      final innerRadius = radius - (major ? 18 : 11);
      final outerRadius = radius - 2;
      final start = Offset(
        center.dx + math.cos(angle) * innerRadius,
        center.dy + math.sin(angle) * innerRadius,
      );
      final end = Offset(
        center.dx + math.cos(angle) * outerRadius,
        center.dy + math.sin(angle) * outerRadius,
      );
      canvas.drawLine(start, end, tickPaint);
    }

    final safeCents = cents.clamp(-50, 50).toDouble();
    final needleAngle = math.pi + ((safeCents + 50) / 100) * math.pi;
    final needleLength = radius - 27;
    final tip = Offset(
      center.dx + math.cos(needleAngle) * needleLength,
      center.dy + math.sin(needleAngle) * needleLength,
    );
    final color = !active
        ? const Color(0xFF8E90A5)
        : safeCents.abs() <= 5
            ? const Color(0xFF6DD9A7)
            : safeCents.abs() <= 18
                ? const Color(0xFFFFC46B)
                : const Color(0xFFFF8D8D);

    final needlePaint = Paint()
      ..color = color
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, tip, needlePaint);
    canvas.drawCircle(tip, 5, Paint()..color = color);
    canvas.drawCircle(center, 9, Paint()..color = const Color(0xFFE9EAF4));
    canvas.drawCircle(center, 4, Paint()..color = const Color(0xFF242638));
  }

  @override
  bool shouldRepaint(covariant _TunerGaugePainter oldDelegate) =>
      oldDelegate.cents != cents || oldDelegate.active != active;
}
