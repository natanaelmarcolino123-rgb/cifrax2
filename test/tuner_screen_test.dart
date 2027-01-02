import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cifrax/screens/tuner_screen.dart';

void main() {
  testWidgets('o indicador do afinador é renderizado sem captura de áudio',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TunerGauge(cents: -18, active: true),
        ),
      ),
    );

    expect(find.byType(TunerGauge), findsOneWidget);
    expect(find.byType(CustomPaint), findsOneWidget);
  });

  testWidgets('o indicador aceita uma nota afinada no centro', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TunerGauge(cents: 0, active: true),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
