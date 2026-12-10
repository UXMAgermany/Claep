import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';
import 'package:claep/shared/widgets/demo_locked.dart';

Widget _app({required bool isDemoGuest, required VoidCallback onPressed}) {
  return ProviderScope(
    overrides: [demoGuestProvider.overrideWithValue(isDemoGuest)],
    child: MaterialApp(
      home: Scaffold(
        body: Center(
          child: DemoLocked(
            child: TextButton(
              onPressed: onPressed,
              child: const Text('Merken'),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('kein Demo-Gast: Kind reagiert normal', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_app(isDemoGuest: false, onPressed: () => taps++));

    await tester.tap(find.text('Merken'));
    await tester.pumpAndSettle();

    expect(taps, 1);
    expect(find.text(kDemoNotice), findsNothing);
  });

  testWidgets('Demo-Gast: Tippen zeigt den Demo-Hinweis statt der Aktion',
      (tester) async {
    var taps = 0;
    await tester.pumpWidget(_app(isDemoGuest: true, onPressed: () => taps++));

    await tester.tap(find.text('Merken'));
    await tester.pumpAndSettle();

    expect(taps, 0);
    expect(find.text(kDemoNotice), findsOneWidget);
    expect(find.text(kDemoNoticeDescription), findsOneWidget);
  });

  testWidgets(
      'Demo-Gast mit Screenreader: Zusatz angesagt, Doppeltipp zeigt nur den '
      'Hinweis', (tester) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    await tester.pumpWidget(_app(isDemoGuest: true, onPressed: () => taps++));

    expect(
      tester.getSemantics(find.byType(DemoLocked)),
      isSemantics(
        label: 'Merken',
        hint: kDemoLockedHint,
        isButton: true,
        hasTapAction: true,
      ),
    );

    // The merged node carries the hint; the child's own node is merged up.
    tester.semantics.tap(
      find.semantics.byPredicate((node) => node.hint == kDemoLockedHint),
    );
    await tester.pumpAndSettle();

    expect(taps, 0);
    expect(find.text(kDemoNotice), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('Demo-Gast: deaktiviertes Kind wird nicht als abgeblendet angesagt',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [demoGuestProvider.overrideWithValue(true)],
        child: const MaterialApp(
          home: Scaffold(
            body: Center(
              child: DemoLocked(
                child: TextButton(onPressed: null, child: Text('Merken')),
              ),
            ),
          ),
        ),
      ),
    );

    expect(
      tester.getSemantics(find.byType(DemoLocked)),
      isSemantics(label: 'Merken', isEnabled: true, hasTapAction: true),
    );
    semantics.dispose();
  });

  testWidgets(
      'Demo-Gast: mit excludeSemantics nur das Label, kein Textfeld',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [demoGuestProvider.overrideWithValue(true)],
        child: const MaterialApp(
          home: Scaffold(
            body: DemoLocked(
              label: 'Kommentar hinzufügen',
              excludeSemantics: true,
              child: TextField(
                decoration: InputDecoration(labelText: 'Kommentar hinzufügen'),
              ),
            ),
          ),
        ),
      ),
    );

    expect(
      tester.getSemantics(find.byType(DemoLocked)),
      isSemantics(
        label: 'Kommentar hinzufügen',
        isButton: true,
        isTextField: false,
        hasTapAction: true,
      ),
    );
    semantics.dispose();
  });
}
