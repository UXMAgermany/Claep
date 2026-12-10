import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/surveys/models/option_results_visibility.dart';
import 'package:claep/features/surveys/models/survey_model.dart';

void main() {
  bool shows(
    SurveyType type, {
    SurveyStatus status = SurveyStatus.active,
    bool breakdownAllowed = false,
    bool isDemoGuest = false,
    bool hasVoted = false,
    bool allVotesUsed = false,
  }) => showsOptionResults(
    type: type,
    status: status,
    breakdownAllowed: breakdownAllowed,
    isDemoGuest: isDemoGuest,
    hasVoted: hasVoted,
    allVotesUsed: allVotesUsed,
  );

  group('aktive Umfrage ohne Freigabe (Neu, Startseite, ausgeloggt)', () {
    test('Ja/Nein: keine Ergebnisse pro Option, auch nach eigener Stimme', () {
      expect(shows(SurveyType.yesNo, hasVoted: true), isFalse);
    });

    test('Mehrfachauswahl: keine Ergebnisse, auch mit allen Stimmen', () {
      expect(
        shows(SurveyType.multiple, hasVoted: true, allVotesUsed: true),
        isFalse,
      );
    });

    test('Demo-Gast: keine Ergebnisse pro Option', () {
      expect(shows(SurveyType.yesNo, isDemoGuest: true), isFalse);
      expect(shows(SurveyType.multiple, isDemoGuest: true), isFalse);
    });
  });

  group('Fertig (Freigabe gesetzt)', () {
    test('Ja/Nein: Ergebnisse nach eigener Stimme', () {
      expect(
        shows(SurveyType.yesNo, breakdownAllowed: true, hasVoted: true),
        isTrue,
      );
    });

    test('Mehrfachauswahl: Ergebnisse erst mit allen Stimmen', () {
      expect(
        shows(SurveyType.multiple, breakdownAllowed: true, hasVoted: true),
        isFalse,
      );
      expect(
        shows(SurveyType.multiple, breakdownAllowed: true, allVotesUsed: true),
        isTrue,
      );
    });

    test('Demo-Gast: Ergebnisse', () {
      expect(
        shows(SurveyType.yesNo, breakdownAllowed: true, isDemoGuest: true),
        isTrue,
      );
    });
  });

  test('abgelaufen: immer Ergebnisse pro Option', () {
    for (final type in SurveyType.values) {
      expect(shows(type, status: SurveyStatus.expired), isTrue);
    }
  });

  test('Wahl: Ergebnisse erst nach Ende, auch mit Freigabe', () {
    expect(
      shows(
        SurveyType.election,
        breakdownAllowed: true,
        hasVoted: true,
        allVotesUsed: true,
        isDemoGuest: true,
      ),
      isFalse,
    );
  });
}
