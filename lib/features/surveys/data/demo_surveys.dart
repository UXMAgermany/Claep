import 'dart:convert';

import 'package:claep/features/surveys/models/survey_model.dart';

/// Surveys the demo guest has voted on, shown under „Fertig". The CMS can't
/// provide them: without a JWT it sends no voters. Same format as a CMS
/// response, votes included; the guest's vote is `kDemoGuestUserId`.
const String kDemoSurveysAsset = 'assets/demo/surveys.json';

/// Parses [kDemoSurveysAsset]. The file has no dates; they are set relative
/// to [now], so the surveys always run for another 365 days.
List<SurveyEntry> parseDemoSurveys(String source, {required DateTime now}) => [
      for (final item in jsonDecode(source) as List<dynamic>)
        SurveyEntry.fromJson({
          ...item as Map<String, dynamic>,
          'createdAt': now.toUtc().toIso8601String(),
          // One hour extra, so the card reads „Noch 365 Tage" and not 364.
          'expiresAt': now
              .add(const Duration(days: 365, hours: 1))
              .toUtc()
              .toIso8601String(),
        }, ''),
    ];
