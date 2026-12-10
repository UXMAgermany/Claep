import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/shared/extensions/snackbar_extension.dart';

void main() {
  Future<void> showSnackbar(
    WidgetTester tester, {
    bool accessibleNavigation = false,
  }) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(accessibleNavigation: accessibleNavigation);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => context.showAppSnackbar(
                'Beitrittsanfrage gesendet',
                action: SnackBarAction(label: 'Rückgängig', onPressed: () {}),
              ),
              child: const Text('Senden'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Senden'));
    await tester.pumpAndSettle();
    expect(find.text('Beitrittsanfrage gesendet'), findsOneWidget);

    await tester.pump(SnackbarX.defaultSnackbarDuration);
    await tester.pumpAndSettle();
  }

  testWidgets('Snackbar mit Aktion schließt nach der Standarddauer',
      (tester) async {
    await showSnackbar(tester);

    expect(find.text('Beitrittsanfrage gesendet'), findsNothing);
  });

  testWidgets('Snackbar mit Aktion bleibt bei aktivem Screenreader offen',
      (tester) async {
    await showSnackbar(tester, accessibleNavigation: true);

    expect(find.text('Beitrittsanfrage gesendet'), findsOneWidget);
  });
}
