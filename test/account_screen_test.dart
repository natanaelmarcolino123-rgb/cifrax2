import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cifrax/screens/account_screen.dart';

void main() {
  testWidgets('a conta informa quando o app está em modo offline', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AccountScreen(onSyncRequested: () async {}),
      ),
    );

    expect(find.text('Minha conta'), findsOneWidget);
    expect(find.text('Modo offline'), findsOneWidget);
    expect(find.textContaining('biblioteca local continua funcionando'), findsOneWidget);
  });
}
