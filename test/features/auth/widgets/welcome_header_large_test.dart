import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/auth/widgets/welcome_header_large.dart';
import 'package:claep/features/tenant/controllers/tenant_provider.dart';

import '../../../helpers/test_tenant.dart';

void main() {
  test('nennt die Gemeinde beim Namen', () {
    expect(welcomeHeadline(testTenant), 'Die Jugendapp für Testdorf');
  });

  test('ohne Tenant bleibt der allgemeine Text', () {
    expect(welcomeHeadline(null), 'Die Jugendapp für deine Gemeinde');
  });

  Widget header() => ProviderScope(
    overrides: [
      currentTenantProvider.overrideWithBuild((ref, notifier) => testTenant),
    ],
    child: const MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: WelcomeHeaderLarge())),
    ),
  );

  testWidgets('ausgeloggt: Registrieren und Einloggen', (tester) async {
    await tester.pumpWidget(header());
    expect(find.text('Registrieren'), findsOneWidget);
    expect(find.text('Einloggen'), findsOneWidget);
  });
}
