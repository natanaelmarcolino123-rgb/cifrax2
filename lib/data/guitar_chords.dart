import '../models/guitar_chord.dart';

const guitarChords = <GuitarChord>[
  GuitarChord(
    name: 'A', fullName: 'Lá maior', family: ChordFamily.major,
    frets: [-1, 0, 2, 2, 2, 0], fingers: [0, 0, 1, 2, 3, 0],
    steps: [
      'Coloque o indicador na 2ª casa da 4ª corda (D).',
      'Coloque o dedo médio na 2ª casa da 3ª corda (G).',
      'Coloque o anelar na 2ª casa da 2ª corda (B).',
      'Deixe a 5ª e a 1ª cordas soltas e não toque a 6ª.',
    ],
    tip: 'Mantenha os três dedos próximos uns dos outros na 2ª casa.',
  ),
  GuitarChord(
    name: 'Am', fullName: 'Lá menor', family: ChordFamily.minor,
    frets: [-1, 0, 2, 2, 1, 0], fingers: [0, 0, 2, 3, 1, 0],
    steps: [
      'Coloque o indicador na 1ª casa da 2ª corda (B).',
      'Coloque o dedo médio na 2ª casa da 4ª corda (D).',
      'Coloque o anelar na 2ª casa da 3ª corda (G).',
      'Deixe a 5ª e a 1ª cordas soltas; evite a 6ª.',
    ],
    tip: 'Deixe espaço para a 1ª corda vibrar sem encostar nos dedos.',
  ),
  GuitarChord(
    name: 'A7', fullName: 'Lá com sétima', family: ChordFamily.seventh,
    frets: [-1, 0, 2, 0, 2, 0], fingers: [0, 0, 2, 0, 3, 0],
    steps: [
      'Coloque o dedo médio na 2ª casa da 4ª corda (D).',
      'Coloque o anelar na 2ª casa da 2ª corda (B).',
      'Mantenha a 5ª, 3ª e 1ª cordas soltas.',
      'Não toque a 6ª corda.',
    ],
  ),
  GuitarChord(
    name: 'Asus2', fullName: 'Lá suspenso de segunda', family: ChordFamily.suspended,
    frets: [-1, 0, 2, 2, 0, 0], fingers: [0, 0, 1, 2, 0, 0],
    steps: [
      'Coloque o indicador na 2ª casa da 4ª corda (D).',
      'Coloque o dedo médio na 2ª casa da 3ª corda (G).',
      'Deixe a 5ª, 2ª e 1ª cordas soltas.',
      'Evite tocar a 6ª corda.',
    ],
  ),
  GuitarChord(
    name: 'C', fullName: 'Dó maior', family: ChordFamily.major,
    frets: [-1, 3, 2, 0, 1, 0], fingers: [0, 3, 2, 0, 1, 0],
    steps: [
      'Coloque o indicador na 1ª casa da 2ª corda (B).',
      'Coloque o dedo médio na 2ª casa da 4ª corda (D).',
      'Coloque o anelar na 3ª casa da 5ª corda (A).',
      'Deixe a 3ª e a 1ª cordas soltas; evite a 6ª.',
    ],
    tip: 'Curve os dedos para não encostar nas cordas vizinhas.',
  ),
  GuitarChord(
    name: 'Cadd9', fullName: 'Dó com nona adicionada', family: ChordFamily.other,
    frets: [-1, 3, 2, 0, 3, 0], fingers: [0, 3, 2, 0, 4, 0],
    steps: [
      'Coloque o dedo médio na 2ª casa da 4ª corda (D).',
      'Coloque o anelar na 3ª casa da 5ª corda (A).',
      'Coloque o mindinho na 3ª casa da 2ª corda (B).',
      'Deixe a 3ª e a 1ª cordas soltas; evite a 6ª.',
    ],
    tip: 'A 2ª corda deve ficar na 3ª casa. Não confunda esta posição com Cadd9/G.',
  ),
  GuitarChord(
    name: 'Cmaj7', fullName: 'Dó maior com sétima maior', family: ChordFamily.seventh,
    frets: [-1, 3, 2, 0, 0, 0], fingers: [0, 3, 2, 0, 0, 0],
    steps: [
      'Coloque o dedo médio na 2ª casa da 4ª corda (D).',
      'Coloque o anelar na 3ª casa da 5ª corda (A).',
      'Deixe a 3ª, 2ª e 1ª cordas soltas.',
      'Evite tocar a 6ª corda.',
    ],
  ),
  GuitarChord(
    name: 'D', fullName: 'Ré maior', family: ChordFamily.major,
    frets: [-1, -1, 0, 2, 3, 2], fingers: [0, 0, 0, 1, 3, 2],
    steps: [
      'Coloque o indicador na 2ª casa da 3ª corda (G).',
      'Coloque o anelar na 3ª casa da 2ª corda (B).',
      'Coloque o dedo médio na 2ª casa da 1ª corda (e).',
      'Toque somente as quatro cordas mais agudas.',
    ],
  ),
  GuitarChord(
    name: 'Dm', fullName: 'Ré menor', family: ChordFamily.minor,
    frets: [-1, -1, 0, 2, 3, 1], fingers: [0, 0, 0, 2, 3, 1],
    steps: [
      'Coloque o indicador na 1ª casa da 1ª corda (e).',
      'Coloque o dedo médio na 2ª casa da 3ª corda (G).',
      'Coloque o anelar na 3ª casa da 2ª corda (B).',
      'A 4ª corda fica solta; não toque as duas cordas mais graves.',
    ],
  ),
  GuitarChord(
    name: 'D7', fullName: 'Ré com sétima', family: ChordFamily.seventh,
    frets: [-1, -1, 0, 2, 1, 2], fingers: [0, 0, 0, 2, 1, 3],
    steps: [
      'Coloque o indicador na 1ª casa da 2ª corda (B).',
      'Coloque o dedo médio na 2ª casa da 3ª corda (G).',
      'Coloque o anelar na 2ª casa da 1ª corda (e).',
      'Deixe a 4ª corda solta e evite as duas cordas graves.',
    ],
  ),
  GuitarChord(
    name: 'Dsus2', fullName: 'Ré suspenso de segunda', family: ChordFamily.suspended,
    frets: [-1, -1, 0, 2, 3, 0], fingers: [0, 0, 0, 1, 3, 0],
    steps: [
      'Coloque o indicador na 2ª casa da 3ª corda (G).',
      'Coloque o anelar na 3ª casa da 2ª corda (B).',
      'Deixe a 4ª e a 1ª cordas soltas.',
      'Evite as duas cordas mais graves.',
    ],
  ),
  GuitarChord(
    name: 'Dm7', fullName: 'Ré menor com sétima', family: ChordFamily.seventh,
    frets: [-1, -1, 0, 2, 1, 1], fingers: [0, 0, 0, 2, 1, 1],
    barre: ChordBarre(fret: 1, startString: 4, endString: 5),
    steps: [
      'Faça uma pequena pestana com o indicador na 1ª casa das duas cordas mais agudas.',
      'Coloque o dedo médio na 2ª casa da 3ª corda (G).',
      'Deixe a 4ª corda solta.',
      'Evite as duas cordas mais graves.',
    ],
    tip: 'A pestana é curta: pressione somente as duas cordas mais agudas.',
  ),
  GuitarChord(
    name: 'E', fullName: 'Mi maior', family: ChordFamily.major,
    frets: [0, 2, 2, 1, 0, 0], fingers: [0, 2, 3, 1, 0, 0],
    steps: [
      'Coloque o indicador na 1ª casa da 3ª corda (G).',
      'Coloque o dedo médio na 2ª casa da 5ª corda (A).',
      'Coloque o anelar na 2ª casa da 4ª corda (D).',
      'As cordas E e B ficam soltas. Toque todas as cordas.',
    ],
  ),
  GuitarChord(
    name: 'Em', fullName: 'Mi menor', family: ChordFamily.minor,
    frets: [0, 2, 2, 0, 0, 0], fingers: [0, 2, 3, 0, 0, 0],
    steps: [
      'Coloque o dedo médio na 2ª casa da 5ª corda (A).',
      'Coloque o anelar na 2ª casa da 4ª corda (D).',
      'Deixe as outras quatro cordas soltas.',
      'Toque todas as seis cordas.',
    ],
  ),
  GuitarChord(
    name: 'Em7', fullName: 'Mi menor com sétima', family: ChordFamily.seventh,
    frets: [0, 2, 0, 0, 0, 0], fingers: [0, 2, 0, 0, 0, 0],
    steps: [
      'Coloque o dedo médio na 2ª casa da 5ª corda (A).',
      'Deixe as outras cinco cordas soltas.',
      'Toque todas as seis cordas.',
    ],
  ),
  GuitarChord(
    name: 'E7', fullName: 'Mi com sétima', family: ChordFamily.seventh,
    frets: [0, 2, 0, 1, 0, 0], fingers: [0, 2, 0, 1, 0, 0],
    steps: [
      'Coloque o indicador na 1ª casa da 3ª corda (G).',
      'Coloque o dedo médio na 2ª casa da 5ª corda (A).',
      'Deixe as outras quatro cordas soltas.',
      'Toque todas as seis cordas.',
    ],
  ),
  GuitarChord(
    name: 'F', fullName: 'Fá maior com pestana', family: ChordFamily.major,
    frets: [1, 3, 3, 2, 1, 1], fingers: [1, 3, 4, 2, 1, 1],
    barre: ChordBarre(fret: 1, startString: 0, endString: 5),
    steps: [
      'Apoie o indicador atravessado na 1ª casa, pressionando as seis cordas: esta é a pestana.',
      'Coloque o dedo médio na 2ª casa da 3ª corda (G).',
      'Coloque o anelar na 3ª casa da 5ª corda (A).',
      'Coloque o mindinho na 3ª casa da 4ª corda (D).',
      'Toque todas as seis cordas e confira se a pestana deixa cada uma soar.',
    ],
    tip: 'Ajuste a posição do indicador e use apenas a pressão necessária.',
  ),
  GuitarChord(
    name: 'Fmaj7', fullName: 'Fá maior com sétima maior', family: ChordFamily.seventh,
    frets: [-1, 3, 3, 2, 1, 0], fingers: [0, 4, 3, 2, 1, 0],
    steps: [
      'Coloque o indicador na 1ª casa da 2ª corda (B).',
      'Coloque o dedo médio na 2ª casa da 3ª corda (G).',
      'Coloque o anelar na 3ª casa da 4ª corda (D).',
      'Coloque o mindinho na 3ª casa da 5ª corda (A).',
      'Deixe a 1ª corda solta e evite a 6ª.',
    ],
  ),
  GuitarChord(
    name: 'G', fullName: 'Sol maior', family: ChordFamily.major,
    frets: [3, 2, 0, 0, 0, 3], fingers: [2, 1, 0, 0, 0, 3],
    steps: [
      'Coloque o indicador na 2ª casa da 5ª corda (A).',
      'Coloque o dedo médio na 3ª casa da 6ª corda (E grave).',
      'Coloque o anelar na 3ª casa da 1ª corda (e aguda).',
      'Deixe as cordas D, G e B soltas. Toque todas as cordas.',
    ],
  ),
  GuitarChord(
    name: 'G7', fullName: 'Sol com sétima', family: ChordFamily.seventh,
    frets: [3, 2, 0, 0, 0, 1], fingers: [2, 1, 0, 0, 0, 3],
    steps: [
      'Coloque o indicador na 2ª casa da 5ª corda (A).',
      'Coloque o dedo médio na 3ª casa da 6ª corda (E grave).',
      'Coloque o anelar na 1ª casa da 1ª corda (e aguda).',
      'Deixe as cordas D, G e B soltas. Toque todas as cordas.',
    ],
  ),
  GuitarChord(
    name: 'B7', fullName: 'Si com sétima', family: ChordFamily.seventh,
    frets: [-1, 2, 1, 2, 0, 2], fingers: [0, 2, 1, 3, 0, 4],
    steps: [
      'Coloque o indicador na 1ª casa da 4ª corda (D).',
      'Coloque o dedo médio na 2ª casa da 5ª corda (A).',
      'Coloque o anelar na 2ª casa da 3ª corda (G).',
      'Coloque o mindinho na 2ª casa da 1ª corda (e).',
      'Deixe a 2ª corda solta e evite a 6ª.',
    ],
  ),
  GuitarChord(
    name: 'Bm', fullName: 'Si menor com pestana', family: ChordFamily.minor,
    frets: [-1, 2, 4, 4, 3, 2], fingers: [0, 1, 3, 4, 2, 1],
    barre: ChordBarre(fret: 2, startString: 1, endString: 5),
    steps: [
      'Faça uma pestana com o indicador na 2ª casa, da 5ª até a 1ª corda.',
      'Coloque o dedo médio na 3ª casa da 2ª corda (B).',
      'Coloque o anelar na 4ª casa da 4ª corda (D).',
      'Coloque o mindinho na 4ª casa da 3ª corda (G).',
      'Evite tocar a 6ª corda.',
    ],
    tip: 'O indicador cobre cinco cordas. Os outros dedos ficam nas casas 3 e 4.',
  ),
];
