import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:frontend/features/auth/data/mock_auth_repository.dart';
import 'package:frontend/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    // Lets SessionController.restore() resolve immediately (empty session)
    // instead of hanging on an unregistered platform channel.
    SharedPreferences.setMockInitialValues({});
  });

  Widget buildApp() => MyApp(authRepository: MockAuthRepository());

  testWidgets('Login screen shows identifier, password and submit button', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildApp());
    // AuthGate shows a splash while restoring the (empty) session.
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('identifierField')), findsOneWidget);
    expect(find.byKey(const Key('passwordField')), findsOneWidget);
    expect(find.byKey(const Key('submitButton')), findsOneWidget);
  });

  testWidgets('Submitting empty form shows validation errors and does not navigate', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('submitButton')));
    await tester.pump();

    expect(find.text('Ingresa tu usuario o correo'), findsOneWidget);
    expect(find.text('Ingresa tu contraseña'), findsOneWidget);
  });

  testWidgets('Valid submit navigates to donor home screen', (WidgetTester tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('identifierField')), 'donante1');
    await tester.enterText(find.byKey(const Key('passwordField')), 'password123');
    await tester.tap(find.byKey(const Key('submitButton')));

    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();

    expect(find.text('Home Donante'), findsOneWidget);
    expect(find.text('Bienvenido, donante1'), findsOneWidget);
  });

  testWidgets('Identifier containing "ong" navigates to NGO home screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('identifierField')), 'ongtest');
    await tester.enterText(find.byKey(const Key('passwordField')), 'password123');
    await tester.tap(find.byKey(const Key('submitButton')));
    await tester.pumpAndSettle();

    expect(find.text('Home ONG'), findsOneWidget);
    expect(find.text('Bienvenido, ongtest'), findsOneWidget);
  });
}
