import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cifrax/app.dart';

void main() {
  testWidgets('CifraX abre na tela inicial com identidade visual nova',
      (tester) async {
    await tester.pumpWidget(const CifraXApp(enablePersistence: false));

    expect(find.text('CifraX'), findsOneWidget);
    expect(find.textContaining('A música começa'), findsOneWidget);
    expect(find.text('SEU SOM, SUA IDENTIDADE'), findsOneWidget);
  });

  testWidgets('a busca apresenta as músicas de demonstração', (tester) async {
    await tester.pumpWidget(const CifraXApp(enablePersistence: false));
    await tester.tap(find.text('Buscar').last);
    await tester.pumpAndSettle();

    expect(find.text('Buscar músicas'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Luz no Caminho'), findsOneWidget);
    expect(find.text('Criar cifra'), findsOneWidget);
  });

  testWidgets('é possível criar, pesquisar e transpor uma cifra própria',
      (tester) async {
    await tester.pumpWidget(const CifraXApp(enablePersistence: false));
    await tester.tap(find.text('Buscar').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Criar cifra'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('song-title')),
      'Canção de Teste',
    );
    await tester.enterText(
      find.byKey(const Key('song-artist')),
      'Meu repertório',
    );
    await tester.enterText(
      find.byKey(const Key('song-content')),
      'B(add11)  G/B\nMinha letra de teste',
    );
    await tester.tap(find.byKey(const Key('save-custom-song')));
    await tester.pumpAndSettle();

    expect(find.text('Canção de Teste'), findsOneWidget);
    await tester.tap(find.text('Canção de Teste'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add_circle_outline_rounded));
    await tester.pumpAndSettle();

    final selectable =
        tester.widget<SelectableText>(find.byType(SelectableText));
    final displayedChordSheet = selectable.textSpan!.toPlainText();
    expect(displayedChordSheet, contains('C(add11)'));
    expect(displayedChordSheet, contains('G#/C'));
    expect(displayedChordSheet, contains('Minha letra de teste'));
  });

  testWidgets('o botão de favorito atualiza na tela da cifra', (tester) async {
    await tester.pumpWidget(const CifraXApp(enablePersistence: false));
    await tester.tap(find.text('Buscar').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Luz no Caminho'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Adicionar aos favoritos'), findsOneWidget);
    await tester.tap(find.byTooltip('Adicionar aos favoritos'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Remover dos favoritos'), findsOneWidget);
  });
}
