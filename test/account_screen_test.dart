import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cifrax/screens/account_screen.dart';
import 'package:cifrax/services/supabase_service.dart';

void main() {
  testWidgets('a conta informa quando o app está em modo offline', (tester) async {
    SupabaseService.reportStartupIssue('Conexão online indisponível para este teste.');

    await tester.pumpWidget(
      MaterialApp(
        home: AccountScreen(onSyncRequested: () async {}),
      ),
    );

    expect(find.text('Minha conta'), findsOneWidget);
    expect(find.text('Modo offline'), findsOneWidget);
    expect(
      find.text('Conexão online indisponível para este teste.'),
      findsOneWidget,
    );

    SupabaseService.clearStartupIssue();
  });
}
