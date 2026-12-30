enum ChordFamily {
  major,
  minor,
  seventh,
  suspended,
  other,
}

extension ChordFamilyLabel on ChordFamily {
  String get label {
    switch (this) {
      case ChordFamily.major:
        return 'Maiores';
      case ChordFamily.minor:
        return 'Menores';
      case ChordFamily.seventh:
        return 'Sétimas';
      case ChordFamily.suspended:
        return 'Suspensos';
      case ChordFamily.other:
        return 'Outros';
    }
  }
}

class ChordBarre {
  const ChordBarre({
    required this.fret,
    required this.startString,
    required this.endString,
    this.finger = 1,
  });

  final int fret;
  // Índices: 0 = 6ª corda (E grave), 5 = 1ª corda (e aguda).
  final int startString;
  final int endString;
  final int finger;
}

class GuitarChord {
  const GuitarChord({
    required this.name,
    required this.fullName,
    required this.family,
    required this.frets,
    required this.fingers,
    required this.steps,
    this.barre,
    this.firstFret = 1,
    this.tip = 'Pressione perto do traste e confira cada corda separadamente.',
  });

  final String name;
  final String fullName;
  final ChordFamily family;

  /// Da 6ª corda (E grave) à 1ª (e aguda).
  /// -1 = abafada, 0 = solta, positivo = casa pressionada.
  final List<int> frets;

  /// 1 = indicador, 2 = médio, 3 = anelar, 4 = mindinho. Zero = sem dedo.
  final List<int> fingers;

  final List<String> steps;
  final ChordBarre? barre;
  final int firstFret;
  final String tip;

  String stringInstruction(int stringIndex) {
    final fret = frets[stringIndex];
    if (fret < 0) return 'Abafada';
    if (fret == 0) return 'Solta';
    if (barre != null &&
        barre!.fret == fret &&
        stringIndex >= barre!.startString &&
        stringIndex <= barre!.endString) {
      return 'Casa $fret • pestana';
    }
    final finger = fingers[stringIndex];
    final fingerName = switch (finger) {
      1 => 'indicador',
      2 => 'médio',
      3 => 'anelar',
      4 => 'mindinho',
      _ => 'dedo',
    };
    return 'Casa $fret • $fingerName';
  }
}
