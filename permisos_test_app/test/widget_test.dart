// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:permisos_test_app/screens/funcionalidades_permisos_screen.dart';

void main() {
  testWidgets('muestra las cuatro secciones de funcionalidades', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: FuncionalidadesPermisosScreen()),
    );

    expect(find.text('Cámara'), findsOneWidget);
    expect(find.text('Micrófono'), findsOneWidget);
    expect(find.text('Red WiFi / Internet'), findsOneWidget);
    expect(find.text('Ubicación'), findsOneWidget);
  });
}
