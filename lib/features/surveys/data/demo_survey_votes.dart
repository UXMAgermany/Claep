import 'dart:math';

import 'package:claep/features/surveys/models/survey_model.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';

/// Highest simulated vote total of a survey.
const int kDemoMaxVotes = 30;

/// User id a survey card gets: the real one, or for the demo guest
/// [kDemoGuestUserId] where the survey holds a guest vote, so the card shows
/// that choice.
int? surveyCardUserId(
  SurveyEntry survey, {
  required int? userId,
  required bool isDemoGuest,
}) {
  if (userId != null || !isDemoGuest) return userId;
  return survey.getUserVoteCount(kDemoGuestUserId) > 0
      ? kDemoGuestUserId
      : null;
}

/// Adds simulated votes to a survey as the CMS sends it. Without a JWT the
/// API leaves the voter relations out, so the demo guest would see 0 votes
/// everywhere.
///
/// A random total from 0 to [kDemoMaxVotes] is spread randomly over the
/// answers. The random numbers are seeded by the survey's documentId, so the
/// same survey shows the same numbers on every load and device. Voter ids are
/// negative and never match a real user.
///
/// In expired surveys the demo guest has voted too: one of the votes is
/// [kDemoGuestUserId], on a random answer.
Map<String, dynamic> withDemoVotes(Map<String, dynamic> json) {
  final random = Random(_seed('${json['documentId'] ?? json['id']}'));
  final expiresAt = DateTime.tryParse('${json['expiresAt']}');
  final guestVoted = expiresAt != null && expiresAt.isBefore(DateTime.now());
  var total = random.nextInt(kDemoMaxVotes + 1);
  if (guestVoted && total == 0) total = 1;
  final result = Map<String, dynamic>.of(json);
  var nextVoterId = kDemoGuestUserId - 1;
  List<Map<String, dynamic>> voters(int count, {bool withGuest = false}) => [
        if (withGuest) {'id': kDemoGuestUserId},
        for (var i = withGuest ? 1 : 0; i < count; i++) {'id': nextVoterId--},
      ];

  switch (json['type']) {
    case 'yes-no':
      final counts = _spread(total, 2, random);
      final guestAnswer = guestVoted ? _guestAnswer(counts, random) : null;
      result['yesVoters'] = voters(counts[0], withGuest: guestAnswer == 0);
      result['noVoters'] = voters(counts[1], withGuest: guestAnswer == 1);
    case 'election':
      final options = _copies(json['options']);
      final counts = _spread(total, options.length, random);
      final guestAnswer = guestVoted ? _guestAnswer(counts, random) : null;
      for (var i = 0; i < options.length; i++) {
        options[i]['electionVoteCount'] = counts[i];
        options[i]['currentUserVoted'] = i == guestAnswer;
      }
      result['options'] = options;
    default:
      final options = _copies(json['options']);
      final customOptions = _copies(json['customOptions']);
      final answers = [
        ...options,
        ...customOptions.where((o) => o['reviewStatus'] == 'approved'),
      ];
      final counts = _spread(total, answers.length, random);
      final guestAnswer = guestVoted ? _guestAnswer(counts, random) : null;
      for (var i = 0; i < answers.length; i++) {
        answers[i]['voters'] = voters(counts[i], withGuest: i == guestAnswer);
      }
      result['options'] = options;
      result['customOptions'] = customOptions;
  }
  return result;
}

List<Map<String, dynamic>> _copies(Object? list) => [
      for (final item in list as List<dynamic>? ?? const [])
        Map<String, dynamic>.of(item as Map<String, dynamic>),
    ];

/// Distributes [total] votes randomly over [count] answers.
List<int> _spread(int total, int count, Random random) {
  final counts = List.filled(count, 0);
  if (count == 0) return counts;
  for (var i = 0; i < total; i++) {
    counts[random.nextInt(count)]++;
  }
  return counts;
}

/// A random answer that got at least one vote; null without votes.
int? _guestAnswer(List<int> counts, Random random) {
  final candidates = [
    for (var i = 0; i < counts.length; i++)
      if (counts[i] > 0) i,
  ];
  if (candidates.isEmpty) return null;
  return candidates[random.nextInt(candidates.length)];
}

/// Stable across runs and platforms, unlike String.hashCode.
int _seed(String text) =>
    text.codeUnits.fold(17, (hash, unit) => (hash * 31 + unit) & 0x7fffffff);
