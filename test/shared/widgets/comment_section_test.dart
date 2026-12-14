import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/auth/controllers/auth_provider.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';
import 'package:claep/shared/models/comment_model.dart';
import 'package:claep/shared/widgets/comment_section.dart';
import 'package:claep/shared/widgets/demo_locked.dart';

import '../../helpers/fake_auth_notifier.dart';

Widget _section({required bool isDemoGuest, bool isLoading = false}) => ProviderScope(
      overrides: [
        authProvider.overrideWith(
          (ref) => FakeAuthNotifier(ref.read(sessionManagerProvider), ref),
        ),
        demoGuestProvider.overrideWithValue(isDemoGuest),
        showsMemberViewProvider.overrideWithValue(isDemoGuest),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: CommentSection(
              documentId: 'doc-1',
              comments: [
                Comment(id: 1, text: 'Super Event!', timestamp: DateTime(2026)),
              ],
              isLoading: isLoading,
              onSubmitComment: (_, _, _, _) async {},
            ),
          ),
        ),
      ),
    );

void main() {
  testWidgets('ausgeloggt: Login-Text statt Kommentaren', (tester) async {
    await tester.pumpWidget(_section(isDemoGuest: false));
    await tester.tap(find.text('Kommentare (1)'));
    await tester.pumpAndSettle();

    expect(find.text('Super Event!'), findsNothing);
    expect(
      find.text(
        'Melde dich an, um Kommentare zu sehen und selber etwas zu schreiben!',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Demo-Gast: Kommentare lesbar, Eingabe zeigt Demo-Hinweis',
      (tester) async {
    await tester.pumpWidget(_section(isDemoGuest: true));
    await tester.tap(find.text('Kommentare (1)'));
    await tester.pumpAndSettle();

    expect(find.text('Super Event!'), findsOneWidget);
    expect(find.text('Unbekannt'), findsOneWidget);

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(find.text(kDemoNotice), findsOneWidget);
  });

  testWidgets('Demo-Gast: Eingabe wird als gesperrte Taste angesagt',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_section(isDemoGuest: true));
    await tester.tap(find.text('Kommentare (1)'));
    await tester.pumpAndSettle();

    expect(
      tester.getSemantics(find.byType(DemoLocked)),
      isSemantics(
        label: 'Kommentar hinzufügen',
        hint: kDemoLockedHint,
        isTextField: false,
      ),
    );
    semantics.dispose();
  });

  testWidgets('lädt: keine Anzahl, Ladeanzeige statt Kommentaren',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_section(isDemoGuest: true, isLoading: true));
    expect(find.text('Kommentare (1)'), findsNothing);

    await tester.tap(find.text('Kommentare'));
    await tester.pump();

    expect(find.text('Super Event!'), findsNothing);
    expect(find.bySemanticsLabel('Kommentare werden geladen'), findsOneWidget);
    semantics.dispose();
  });
}
