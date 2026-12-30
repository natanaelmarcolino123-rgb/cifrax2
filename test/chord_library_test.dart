import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cifrax/screens/chord_library_screen.dart';

void main() {
  testWidgets('abre a nova ficha de Cadd9', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ChordLibraryScreen()),
    );

    await tester.enterText(find.byType(TextField), 'Cadd9');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cadd9').last);
    await tester.pumpAndSettle();

    expect(find.text('Como montar o acorde'), findsOneWidget);
    expect(find.text('Dó com nona adicionada'), findsOneWidget);
    expect(find.text('DIAGRAMA DO ACORDE'), findsOneWidget);
    expect(find.text('Como posicionar os dedos'), findsOneWidget);
  });

  testWidgets('abre a ficha de F com categoria de pestana',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ChordLibraryScreen()),
    );

    await tester.enterText(find.byType(TextField), 'F');
    await tester.pumpAndSettle();
    await tester.tap(find.text('F').last);
    await tester.pumpAndSettle();

    expect(find.text('Como montar o acorde'), findsOneWidget);
    expect(find.text('Fá maior com pestana'), findsOneWidget);
    expect(find.text('Com pestana'), findsOneWidget);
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
