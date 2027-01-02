import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cifrax/app.dart';


Future<void> _createTestSong(
  WidgetTester tester, {
  String title = 'Música de Teste',
  String content = '[Intro]\\nG  D  Em  C\\nQuando a noite vem chegar',
}) async {
  await tester.tap(find.text('Criar cifra'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('song-title')), title);
  await tester.enterText(find.byKey(const Key('song-artist')), 'Artista de teste');
  await tester.enterText(find.byKey(const Key('song-content')), content);
  await tester.tap(find.byKey(const Key('save-custom-song')));
  await tester.pumpAndSettle();
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('CifraX abre na tela inicial com identidade visual nova',
      (tester) async {
    await tester.pumpWidget(const CifraXApp(enablePersistence: false));

    expect(find.text('CifraX'), findsOneWidget);
    expect(find.textContaining('A música começa'), findsOneWidget);
    expect(find.text('TOQUE COM LIBERDADE'), findsOneWidget);
    expect(find.text('Afinador'), findsOneWidget);
  });

  testWidgets('a busca não apresenta músicas fictícias e permite criar cifra', (tester) async {
    await tester.pumpWidget(const CifraXApp(enablePersistence: false));
    await tester.tap(find.text('Buscar').last);
    await tester.pumpAndSettle();

    expect(find.text('Explorar músicas'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Luz no Caminho'), findsNothing);
    expect(find.text('Criar cifra'), findsOneWidget);
  });

  testWidgets('a área da Harpa Cristã tem pesquisa própria e fonte oficial',
      (tester) async {
    await tester.pumpWidget(const CifraXApp(enablePersistence: false));
    await tester.tap(find.text('Buscar').last);
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'Harpa Cristã'));
    await tester.pumpAndSettle();

    expect(find.text('Harpa Cristã'), findsNWidgets(2));
    expect(find.text('Site oficial da Harpa Cristã'), findsOneWidget);
    expect(find.text('Número ou título do hino'), findsOneWidget);
    expect(
      find.textContaining('autorização'),
      findsOneWidget,
    );
  });

  testWidgets('a área de artistas identifica o catálogo de metadados',
      (tester) async {
    await tester.pumpWidget(const CifraXApp(enablePersistence: false));
    await tester.tap(find.text('Buscar').last);
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'Artistas'));
    await tester.pumpAndSettle();

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.decoration!.hintText, 'Nome do artista ou banda');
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

    // A notificação de salvamento pode cobrir a primeira linha da lista.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Canção de Teste'), findsOneWidget);
    await tester.ensureVisible(find.text('Canção de Teste'));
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

  testWidgets('o capotraste muda as formas sem mudar o tom que soa',
      (tester) async {
    await tester.pumpWidget(const CifraXApp(enablePersistence: false));
    await tester.tap(find.text('Buscar').last);
    await tester.pumpAndSettle();
    await _createTestSong(tester, title: 'Cifra para Capo');
    await tester.tap(find.text('Cifra para Capo'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButton<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Casa 2').last);
    await tester.pumpAndSettle();

    expect(find.text('TOM QUE SOA'), findsOneWidget);
    expect(find.text('G'), findsOneWidget);
    expect(find.text('Formas: F'), findsOneWidget);
    expect(
      find.text('Com capo 2, faça as formas de F para soar em G.'),
      findsOneWidget,
    );

    final selectable =
        tester.widget<SelectableText>(find.byType(SelectableText));
    expect(
      selectable.textSpan!.toPlainText(),
      contains('[Intro]\nF  C  Dm  A#'),
    );
  });

  testWidgets('uma cifra própria pode ser editada e excluída', (tester) async {
    await tester.pumpWidget(const CifraXApp(enablePersistence: false));
    await tester.tap(find.text('Buscar').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Criar cifra'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('song-title')),
      'Minha Cifra',
    );
    await tester.enterText(
      find.byKey(const Key('song-content')),
      'G  D\nLetra original',
    );
    await tester.tap(find.byKey(const Key('save-custom-song')));
    await tester.pumpAndSettle();
    // A notificação de salvamento ocupa a parte inferior da tela por alguns
    // segundos; aguarde sua saída antes de tocar na ação da lista.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    final optionsButton = find.byTooltip('Ações da cifra');
    expect(optionsButton, findsOneWidget);
    await tester.tap(optionsButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editar'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('song-title')),
      'Minha Cifra Atualizada',
    );
    await tester.tap(find.byKey(const Key('save-custom-song')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    expect(find.text('Minha Cifra Atualizada'), findsOneWidget);

    final deleteOptionsButton = find.byTooltip('Ações da cifra');
    expect(deleteOptionsButton, findsOneWidget);
    await tester.tap(deleteOptionsButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Excluir'));
    await tester.pumpAndSettle();

    expect(find.text('Minha Cifra Atualizada'), findsNothing);
  });

  testWidgets('o botão de favorito atualiza na tela da cifra', (tester) async {
    await tester.pumpWidget(const CifraXApp(enablePersistence: false));
    await tester.tap(find.text('Buscar').last);
    await tester.pumpAndSettle();
    await _createTestSong(tester, title: 'Favorita de Teste');
    await tester.tap(find.text('Favorita de Teste'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Adicionar aos favoritos'), findsOneWidget);
    await tester.tap(find.byTooltip('Adicionar aos favoritos'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Remover dos favoritos'), findsOneWidget);
  });

  testWidgets(
      'os acordes aparecem destacados e as quebras de linha são preservadas',
      (tester) async {
    await tester.pumpWidget(const CifraXApp(enablePersistence: false));
    await tester.tap(find.text('Buscar').last);
    await tester.pumpAndSettle();
    await _createTestSong(tester, title: 'Acordes em Teste');
    await tester.tap(find.text('Acordes em Teste'));
    await tester.pumpAndSettle();

    final selectable =
        tester.widget<SelectableText>(find.byType(SelectableText));
    final spans = <TextSpan>[];

    void collect(InlineSpan span) {
      if (span is! TextSpan) return;
      spans.add(span);
      for (final child in span.children ?? const <InlineSpan>[]) {
        collect(child);
      }
    }

    collect(selectable.textSpan!);
    expect(
      spans.any((span) => span.style?.fontFamily == 'monospace'),
      isTrue,
    );
    expect(
      spans.any(
        (span) => span.text == 'G' && span.style?.backgroundColor != null,
      ),
      isTrue,
    );

    final plainText = selectable.textSpan!.toPlainText();
    expect(plainText, contains('[Intro]\nG  D  Em  C\n'));
    expect(plainText, contains('Quando a noite vem chegar'));
    expect(plainText, isNot(contains(r'\n')));
  });

}
