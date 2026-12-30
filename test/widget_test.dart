import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cifrax/app.dart';

void main() {
  testWidgets('CifraX abre na tela inicial', (tester) async {
    await tester.pumpWidget(const CifraXApp(enablePersistence: false));

    expect(find.text('CifraX'), findsOneWidget);
    expect(find.text('Toque sua próxima música.'), findsOneWidget);
    expect(find.text('Biblioteca de acordes'), findsNothing);
  });

  testWidgets('a busca apresenta as músicas de demonstração', (tester) async {
    await tester.pumpWidget(const CifraXApp(enablePersistence: false));
    await tester.tap(find.text('Buscar').last);
    await tester.pumpAndSettle();

    expect(find.text('Buscar músicas'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Luz no Caminho'), findsOneWidget);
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
