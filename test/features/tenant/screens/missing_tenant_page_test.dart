import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';
import 'package:claep/features/tenant/screens/missing_tenant_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _app() => ProviderScope(
      overrides: [demoGuestProvider.overrideWithValue(false)],
      child: const MaterialApp(home: MissingTenantPage()),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('zeigt Einleitung und beide Karten', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.text('Gemeinde nicht dabei?'), findsOneWidget);
    expect(
      find.textContaining('CLÄP ist noch nicht überall verfügbar.'),
      findsOneWidget,
    );
    expect(find.text('Du vermisst deine Gemeinde in CLÄP?'), findsOneWidget);
    expect(find.text('Gemeinde vorschlagen'), findsOneWidget);
    expect(
      find.text('Du möchtest CLÄP für deine Gemeinde kennenlernen?'),
      findsOneWidget,
    );
    expect(find.text('Kontakt aufnehmen'), findsOneWidget);
  });

  testWidgets('Kartentitel sind Überschriften', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(
      tester.getSemantics(find.text('Du vermisst deine Gemeinde in CLÄP?')),
      isSemantics(label: 'Du vermisst deine Gemeinde in CLÄP?', isHeader: true),
    );
    semantics.dispose();
  });
}
