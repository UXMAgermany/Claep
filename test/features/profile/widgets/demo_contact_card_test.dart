import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/profile/widgets/demo_contact_card.dart';
import 'package:claep/router/controllers/app_router.gr.dart';

import '../../../helpers/fake_router.dart';

void main() {
  testWidgets('Button öffnet das Kontaktformular', (tester) async {
    final router = FakeRouter();
    await tester.pumpWidget(
      MaterialApp(
        home: withFakeRouter(
          router,
          const Scaffold(body: DemoContactCard()),
        ),
      ),
    );

    expect(
      find.text('Du möchtest CLÄP für deine Gemeinde kennenlernen?'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(OutlinedButton, 'Kontakt aufnehmen'));
    await tester.pumpAndSettle();

    expect(router.pushed.single, isA<ContactRequestRoute>());
  });

  testWidgets('Überschrift ist für VoiceOver eine Überschrift', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: withFakeRouter(
          FakeRouter(),
          const Scaffold(body: DemoContactCard()),
        ),
      ),
    );

    expect(
      tester.getSemantics(
        find.text('Du möchtest CLÄP für deine Gemeinde kennenlernen?'),
      ),
      isSemantics(isHeader: true),
    );
    semantics.dispose();
  });
}
