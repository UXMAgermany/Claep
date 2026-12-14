import 'package:claep/features/surveys/models/survey_model.dart';

/// Whether a survey card shows the votes per option. The total always shows.
///
/// Active surveys show them only where [breakdownAllowed] is set (the „Fertig“
/// tab); in „Neu“, on Home and logged out only the total is visible. Expired
/// surveys always show them, elections only once they ended.
bool showsOptionResults({
  required SurveyType type,
  required SurveyStatus status,
  required bool breakdownAllowed,
  required bool isDemoGuest,
  required bool hasVoted,
  required bool allVotesUsed,
}) {
  if (status == SurveyStatus.expired) return true;
  if (type == SurveyType.election || !breakdownAllowed) return false;
  if (isDemoGuest) return true;
  return type == SurveyType.yesNo ? hasVoted : allVotesUsed;
}
