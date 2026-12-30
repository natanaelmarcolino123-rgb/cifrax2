class ChordTransposer {
  static const List<String> _sharpNotes = [
    'C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B',
  ];

  static const Map<String, String> _enharmonic = {
    'Db': 'C#',
    'Eb': 'D#',
    'Gb': 'F#',
    'Ab': 'G#',
    'Bb': 'A#',
  };

  static final RegExp _chordPattern = RegExp(
    r'^([A-G](?:#|b)?)(maj(?:7|9|11|13)?|M7|7M|m7b5|m(?:7|9|11|13)?|dim7?|aug|sus2|sus4|sus|add9|add11|add13|6|7|9|11|13|5)?(\((?:add)?(?:b|#)?(?:5|9|11|13|b9|#9|b5|#5)\))?(?:/([A-G](?:#|b)?))?$',
  );

  static final RegExp _nonWhitespace = RegExp(r'\S+');

  static bool isChordToken(String token) => _chordPattern.hasMatch(token);

  static String _transposeRoot(String root, int semitones) {
    final normalized = _enharmonic[root] ?? root;
    final index = _sharpNotes.indexOf(normalized);
    if (index < 0) return root;
    final shifted = (index + (semitones % 12) + 12) % 12;
    return _sharpNotes[shifted];
  }

  static String transposeChord(String chord, int semitones) {
    if (semitones == 0) return chord;
    final match = _chordPattern.firstMatch(chord);
    if (match == null) return chord;
    final root = _transposeRoot(match.group(1)!, semitones);
    final suffix = match.group(2) ?? '';
    final extension = match.group(3) ?? '';
    final bass = match.group(4);
    final bassPart = bass == null ? '' : '/' + _transposeRoot(bass, semitones);
    return root + suffix + extension + bassPart;
  }

  static String transposeText(String text, int semitones) {
    if (semitones == 0 || text.isEmpty) return text;

    return text.split('\n').map((line) {
      final leading = RegExp(r'^\s*').firstMatch(line)!.group(0)!;
      final unindented = line.substring(leading.length);
      final section = RegExp(r'^(\[[^\]]+\]\s*)').firstMatch(unindented);
      final prefix = section?.group(0) ?? '';
      final chordLine = unindented.substring(prefix.length);
      final tokens = chordLine.trim().isEmpty
          ? <String>[]
          : chordLine.trim().split(RegExp(r'\s+'));
      final isChordLine = tokens.isNotEmpty && tokens.every(isChordToken);

      if (!isChordLine) return line;

      // Substitui apenas os tokens; os espaços originais ficam intactos
      // para preservar o alinhamento entre acordes e letra.
      final changed = chordLine.replaceAllMapped(
        _nonWhitespace,
        (match) => transposeChord(match.group(0)!, semitones),
      );
      return leading + prefix + changed;
    }).join('\n');
  }
}
