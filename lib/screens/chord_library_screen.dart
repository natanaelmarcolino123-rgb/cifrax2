import 'package:flutter/material.dart';
import '../data/guitar_chords.dart';
import '../models/guitar_chord.dart';
import '../widgets/chord_diagram.dart';
import 'chord_detail_screen.dart';

class ChordLibraryScreen extends StatefulWidget {
  const ChordLibraryScreen({super.key});

  @override
  State<ChordLibraryScreen> createState() => _ChordLibraryScreenState();
}

class _ChordLibraryScreenState extends State<ChordLibraryScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  ChordFamily? _selectedFamily;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp('[áàãâä]'), 'a')
        .replaceAll(RegExp('[éèêë]'), 'e')
        .replaceAll(RegExp('[íìîï]'), 'i')
        .replaceAll(RegExp('[óòõôö]'), 'o')
        .replaceAll(RegExp('[úùûü]'), 'u')
        .replaceAll('ç', 'c');
  }

  void _openChord(GuitarChord chord) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChordDetailScreen(chord: chord),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final query = _normalize(_query.trim());
    final filtered = guitarChords.where((chord) {
      final matchesQuery = query.isEmpty ||
          _normalize(chord.name + ' ' + chord.fullName).contains(query);
      final matchesFamily =
          _selectedFamily == null || chord.family == _selectedFamily;
      return matchesQuery && matchesFamily;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Biblioteca de acordes'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: Text(
                guitarChords.length.toString() + ' acordes',
                style: const TextStyle(color: Colors.white54, fontSize: 11),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Buscar acorde ou nome (ex.: Am, Dó)',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Limpar busca',
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              children: [
                _FamilyChip(
                  label: 'Todos',
                  selected: _selectedFamily == null,
                  onTap: () => setState(() => _selectedFamily = null),
                ),
                for (final family in ChordFamily.values)
                  _FamilyChip(
                    label: family.label,
                    selected: _selectedFamily == family,
                    onTap: () => setState(() => _selectedFamily = family),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 10),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Acordes essenciais',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                  ),
                ),
                Text(
                  filtered.length.toString() + ' resultados',
                  style: const TextStyle(color: Colors.white54, fontSize: 10),
                ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Text(
                      'Nenhum acorde encontrado.',
                      style: TextStyle(color: Colors.white70),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.88,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) => _ChordCard(
                      chord: filtered[index],
                      onTap: () => _openChord(filtered[index]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _FamilyChip extends StatelessWidget {
  const _FamilyChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 7),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        labelStyle: TextStyle(
          color: selected ? const Color(0xFF171827) : Colors.white70,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
        selectedColor: const Color(0xFFA78BFA),
        backgroundColor: const Color(0xFF171827),
        side: BorderSide(
          color: selected
              ? const Color(0xFFA78BFA)
              : const Color(0x33A78BFA),
        ),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}

class _ChordCard extends StatelessWidget {
  const _ChordCard({required this.chord, required this.onTap});

  final GuitarChord chord;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF171827),
      borderRadius: BorderRadius.circular(21),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(21),
        child: Container(
          padding: const EdgeInsets.fromLTRB(9, 12, 9, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(21),
            border: Border.all(color: const Color(0x2EA78BFA)),
          ),
          child: Column(
            children: [
              Text(
                chord.name,
                style: const TextStyle(
                  color: Color(0xFFA78BFA),
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                chord.family.label,
                style: const TextStyle(
                  color: Colors.white38,
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Expanded(
                child: ChordDiagram(chord: chord, height: 125),
              ),
              const SizedBox(height: 2),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.touch_app_outlined,
                    size: 12,
                    color: Color(0xFF55D6E8),
                  ),
                  SizedBox(width: 4),
                  Text(
                    'VER COMO FAZER',
                    style: TextStyle(
                      color: Colors.white60,
                      fontSize: 8,
                      letterSpacing: 0.7,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
