import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/events/widgets/event_bookmark_button.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';
import 'package:claep/shared/widgets/demo_locked.dart';

Widget _app({required bool isDemoGuest, required VoidCallback onTap}) =>
    ProviderScope(
      overrides: [demoGuestProvider.overrideWithValue(isDemoGuest)],
      child: MaterialApp(
        home: Scaffold(
          body: EventBookmarkButton(isBookmarked: false, onTap: onTap),
        ),
      ),
    );

void main() {
  testWidgets('hat für Screenreader den Namen „Merken“', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_app(isDemoGuest: false, onTap: () {}));
    // IconButton exposes its tooltip, which screen readers announce.
    expect(
      find.semantics.byPredicate((node) => node.tooltip == 'Merken'),
      findsOne,
    );
    semantics.dispose();
  });

  testWidgets('Demo-Gast: Tippen zeigt den Demo-Hinweis', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_app(isDemoGuest: true, onTap: () => taps++));

    await tester.tap(find.byType(EventBookmarkButton));
    await tester.pumpAndSettle();

    expect(taps, 0);
    expect(find.text(kDemoNotice), findsOneWidget);
  });
}
