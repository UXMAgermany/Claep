import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/surveys/data/demo_survey_votes.dart';
import 'package:claep/features/surveys/data/demo_surveys.dart';
import 'package:claep/features/surveys/models/survey_model.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';
import 'package:claep/shared/utils/media_url.dart';

/// Minimal demo data, independent of the content of the real asset file.
String _fixture() => jsonEncode([
  {
    'id': -1,
    'documentId': 'demo-a',
    'title': 'A',
    'type': 'yes-no',
    'image': {'url': 'assets/demo/a.jpg'},
    'yesVoters': [
      {'id': kDemoGuestUserId},
      {'id': -2},
    ],
    'noVoters': [],
  },
]);

void main() {
  group('parseDemoSurveys', () {
    final survey = parseDemoSurveys(_fixture(), now: DateTime.now()).single;

    test('läuft noch 365 Tage, vom Gast abgestimmt', () {
      expect(survey.getTimeRemaining(), 'Noch 365 Tage');
      expect(survey.getStatus(kDemoGuestUserId), SurveyStatus.completed);
      expect(survey.getUserVote(kDemoGuestUserId), 'yes');
    });

    test('Stimmen aus der Datei, App-Bild bleibt ein Asset-Pfad', () {
      expect(survey.yesVoteCount, 2);
      expect(survey.imageUrl, 'assets/demo/a.jpg');
    });

    test('Karte bekommt die Schein-ID', () {
      expect(
        surveyCardUserId(survey, userId: null, isDemoGuest: true),
        kDemoGuestUserId,
      );
    });
  });

  // Content of assets/demo/surveys.json may change freely; these only catch
  // mistakes that break the demo.
  group('assets/demo/surveys.json', () {
    final surveys = parseDemoSurveys(
      File(kDemoSurveysAsset).readAsStringSync(),
      now: DateTime.now(),
    );

    test(
      'jede Umfrage ist vom Gast abgestimmt, sonst fehlt sie in „Fertig“',
      () {
        expect(surveys, isNotEmpty);
        for (final survey in surveys) {
          expect(
            survey.hasUserVoted(kDemoGuestUserId),
            isTrue,
            reason: survey.title,
          );
        }
      },
    );

    test('Bilder existieren', () {
      for (final survey in surveys) {
        final url = survey.imageUrl;
        if (url == null) continue;
        expect(isAssetImage(url), isTrue, reason: survey.title);
        expect(File(url).existsSync(), isTrue, reason: url);
      }
    });
  });
}
