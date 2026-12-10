import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/shared/widgets/discard_creation_dialog.dart';

/// Opens [open] from a button and stores its result in [results].
Widget _host(Future<bool> Function(BuildContext) open, List<bool> results) =>
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async => results.add(await open(context)),
            child: const Text('öffnen'),
          ),
        ),
      ),
    );

void main() {
  testWidgets('confirmDiscard zeigt die übergebenen Texte', (tester) async {
    final results = <bool>[];
    await tester.pumpWidget(_host(
      (context) => confirmDiscard(
        context,
        title: 'Nachricht verwerfen?',
        message: 'Wenn du jetzt schließt, gehen deine Eingaben verloren.',
        discardLabel: 'Verwerfen',
      ),
      results,
    ));
    await tester.tap(find.text('öffnen'));
    await tester.pumpAndSettle();

    expect(find.text('Nachricht verwerfen?'), findsOneWidget);
    expect(
      find.text('Wenn du jetzt schließt, gehen deine Eingaben verloren.'),
      findsOneWidget,
    );
    expect(find.text('Weiter bearbeiten'), findsOneWidget);

    await tester.tap(find.text('Verwerfen'));
    await tester.pumpAndSettle();
    expect(results, [true]);
  });

  testWidgets('„Weiter bearbeiten“ liefert false', (tester) async {
    final results = <bool>[];
    await tester.pumpWidget(_host(confirmDiscardCreation, results));
    await tester.tap(find.text('öffnen'));
    await tester.pumpAndSettle();

    expect(find.text('Erstellung abbrechen?'), findsOneWidget);
    await tester.tap(find.text('Weiter bearbeiten'));
    await tester.pumpAndSettle();
    expect(results, [false]);
  });
}
