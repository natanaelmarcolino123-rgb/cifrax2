import 'package:flutter/material.dart';
import '../models/guitar_chord.dart';
import '../widgets/chord_diagram.dart';

class ChordDetailScreen extends StatelessWidget {
  const ChordDetailScreen({super.key, required this.chord});

  final GuitarChord chord;

  static const _stringNames = [
    'E (6ª corda)',
    'A (5ª corda)',
    'D (4ª corda)',
    'G (3ª corda)',
    'B (2ª corda)',
    'e (1ª corda)',
  ];

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: const Text('Como montar o acorde')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 32),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      chord.name,
                      style: const TextStyle(
                        fontSize: 34,
                        height: 1.05,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.6,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      chord.fullName,
                      style: const TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
              ),
              _InfoPill(label: chord.barre == null ? chord.family.label : 'Com pestana'),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 18, 14, 16),
            decoration: BoxDecoration(
              color: const Color(0xFF171827),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: accent.withValues(alpha: 0.34)),
            ),
            child: Column(
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'DIAGRAMA DO ACORDE',
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 10,
                      letterSpacing: 1.35,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                ChordDiagram(chord: chord, height: 230),
                const SizedBox(height: 12),
                const Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    _LegendItem(symbol: '1', label: 'Indicador'),
                    _LegendItem(symbol: '2', label: 'Médio'),
                    _LegendItem(symbol: '3', label: 'Anelar'),
                    _LegendItem(symbol: '4', label: 'Mindinho'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const _SectionTitle(
            title: 'Como posicionar os dedos',
            subtitle: 'Siga a ordem para montar o acorde.',
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < chord.steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: const Color(0xFF171827),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 29,
                      height: 29,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.17),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(
                        (i + 1).toString(),
                        style: TextStyle(
                          color: accent,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text(
                          chord.steps[i],
                          style: const TextStyle(
                            color: Colors.white,
                            height: 1.4,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 10),
          const _SectionTitle(
            title: 'O que fazer com cada corda',
            subtitle: 'Da mais grossa à mais fina.',
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF171827),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                for (var i = 0; i < 6; i++)
                  _StringInstructionRow(
                    name: _stringNames[i],
                    instruction: chord.stringInstruction(i),
                    isLast: i == 5,
                    accent: accent,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: accent.withValues(alpha: 0.24)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lightbulb_outline_rounded, color: accent),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(
                    chord.tip,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 13),
          const Text(
            'DICA DE ESTUDO',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 10,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Monte o acorde devagar e toque cada corda individualmente. Se alguma nota não soar, ajuste a ponta dos dedos e confira se eles não estão encostando nas cordas vizinhas.',
            style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.45),
          ),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0x22A78BFA),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0x55A78BFA)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFFA78BFA),
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.symbol, required this.label});
  final String symbol;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 19,
          height: 19,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Color(0xFFA78BFA),
            shape: BoxShape.circle,
          ),
          child: Text(
            symbol,
            style: const TextStyle(
              color: Color(0xFF171827),
              fontSize: 10,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 10),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          style: const TextStyle(color: Colors.white54, fontSize: 11),
        ),
      ],
    );
  }
}

class _StringInstructionRow extends StatelessWidget {
  const _StringInstructionRow({
    required this.name,
    required this.instruction,
    required this.isLast,
    required this.accent,
  });

  final String name;
  final String instruction;
  final bool isLast;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final isMuted = instruction == 'Abafada';
    final isOpen = instruction == 'Solta';
    final color = isMuted
        ? Colors.orangeAccent
        : isOpen
            ? Colors.lightGreenAccent
            : accent;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: Colors.white10)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              name,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
          Text(
            instruction,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
