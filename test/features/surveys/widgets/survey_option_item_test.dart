import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/surveys/models/survey_model.dart';
import 'package:claep/features/surveys/widgets/survey_option_item.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';
import 'package:claep/shared/widgets/demo_locked.dart';

void main() {
  testWidgets('Demo-Gast: Ergebnis sichtbar, Tippen zeigt Demo-Hinweis',
      (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [demoGuestProvider.overrideWithValue(true)],
        child: MaterialApp(
          home: Scaffold(
            body: SurveyOptionItem(
              option: SurveyOption(text: 'Pizza', voterIds: [1, 2, 3]),
              totalVotes: 4,
              showResults: true,
              onTap: () => taps++,
            ),
          ),
        ),
      ),
    );

    expect(find.text('3'), findsOneWidget);
    await tester.tap(find.text('Pizza'));
    await tester.pumpAndSettle();
    expect(taps, 0);
    expect(find.text(kDemoNotice), findsOneWidget);
  });
}
