import 'package:flutter_test/flutter_test.dart';
import 'package:cifrax/app.dart';

void main() {
  testWidgets('CifraX abre na tela inicial', (tester) async {
    await tester.pumpWidget(const CifraXApp());

    expect(find.text('CifraX'), findsOneWidget);
    expect(find.text('Toque sua próxima música.'), findsOneWidget);
    expect(find.text('Buscar'), findsOneWidget);
  });

  testWidgets('navega para a busca de músicas', (tester) async {
    await tester.pumpWidget(const CifraXApp());
    await tester.tap(find.text('Buscar').last);
    await tester.pumpAndSettle();

    expect(find.text('Buscar músicas'), findsOneWidget);
    expect(find.byHintText('Digite música ou artista'), findsOneWidget);
  });
}
