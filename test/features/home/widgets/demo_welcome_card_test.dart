import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/home/widgets/demo_welcome_card.dart';
import 'package:claep/router/controllers/app_router.gr.dart';

import '../../../helpers/fake_router.dart';

void main() {
  testWidgets('Button öffnet die Gemeindeauswahl', (tester) async {
    final router = FakeRouter();
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: withFakeRouter(
            router,
            const Scaffold(body: DemoWelcomeCard()),
          ),
        ),
      ),
    );

    expect(find.text('Willkommen im Demo-Modus'), findsOneWidget);

    await tester.tap(find.text('Andere Gemeinde auswählen'));
    await tester.pumpAndSettle();

    expect(router.pushed.single, isA<TenantSelectionRoute>());
  });
}
