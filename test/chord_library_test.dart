import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cifrax/screens/chord_library_screen.dart';

void main() {
  testWidgets('abre a ficha completa de Cadd9 com posições corretas',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ChordLibraryScreen()),
    );

    await tester.enterText(find.byType(TextField), 'Cadd9');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cadd9').last);
    await tester.pumpAndSettle();

    expect(find.text('Como montar o acorde'), findsOneWidget);
    expect(find.text('Dó com nona adicionada'), findsOneWidget);
    expect(
      find.text('Coloque o dedo médio na 2ª casa da 4ª corda (D).'),
      findsOneWidget,
    );
    expect(
      find.text('Coloque o anelar na 3ª casa da 5ª corda (A).'),
      findsOneWidget,
    );
    expect(
      find.text('Coloque o mindinho na 3ª casa da 2ª corda (B).'),
      findsOneWidget,
    );
    expect(find.text('Casa 3 • mindinho'), findsOneWidget);
  });

  testWidgets('a ficha de F explica a pestana completa', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ChordLibraryScreen()),
    );

    await tester.enterText(find.byType(TextField), 'F');
    await tester.pumpAndSettle();
    await tester.tap(find.text('F').last);
    await tester.pumpAndSettle();

    expect(
      find.textContaining('pressionando as seis cordas'),
      findsOneWidget,
    );
    expect(find.text('Casa 1 • pestana'), findsNWidgets(3));
  });

  testWidgets('a busca encontra Dó mesmo sem acento', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ChordLibraryScreen()),
    );

    await tester.enterText(find.byType(TextField), 'Do maior');
    await tester.pumpAndSettle();

    expect(find.text('C'), findsOneWidget);
    expect(find.text('D'), findsNothing);
  });
}
