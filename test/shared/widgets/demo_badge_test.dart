import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';
import 'package:claep/shared/widgets/demo_badge.dart';

Future<void> _pump(WidgetTester tester, {required bool isDemoGuest}) {
  return tester.pumpWidget(
    ProviderScope(
      overrides: [demoGuestProvider.overrideWithValue(isDemoGuest)],
      child: const MaterialApp(home: Scaffold(body: DemoBadge())),
    ),
  );
}

void main() {
  testWidgets('Demo-Gast: Badge mit Screenreader-Label', (tester) async {
    await _pump(tester, isDemoGuest: true);

    expect(find.bySemanticsLabel('Demo-Modus'), findsOneWidget);
  });

  testWidgets('kein Demo-Gast: kein Badge', (tester) async {
    await _pump(tester, isDemoGuest: false);

    expect(find.text('Demo'), findsNothing);
  });
}
