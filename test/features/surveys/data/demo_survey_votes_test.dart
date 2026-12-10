import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/surveys/data/demo_survey_votes.dart';
import 'package:claep/features/surveys/models/survey_model.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';

Map<String, dynamic> _survey(
  String documentId,
  String type, {
  bool expired = false,
}) =>
    {
      'id': 1,
      'documentId': documentId,
      'title': 'Umfrage',
      'type': type,
      'expiresAt':
          expired ? '2020-01-01T00:00:00.000Z' : '2099-01-01T00:00:00.000Z',
      'createdAt': '2026-01-01T00:00:00.000Z',
      'options': [
        {'text': 'A'},
        {'text': 'B'},
        {'text': 'C'},
      ],
      'customOptions': [
        {
          'id': 7,
          'documentId': 'custom-approved',
          'text': 'Eigene',
          'reviewStatus': 'approved',
        },
        {
          'id': 8,
          'documentId': 'custom-pending',
          'text': 'Offen',
          'reviewStatus': 'pending',
        },
      ],
    };

SurveyEntry _parse(Map<String, dynamic> json) =>
    SurveyEntry.fromJson(withDemoVotes(json), 'http://cms.test');

void main() {
  test('gleiche Umfrage, gleiche Zahlen', () {
    final a = _parse(_survey('abc', 'multiple'));
    final b = _parse(_survey('abc', 'multiple'));
    expect(
      a.options!.map((o) => o.voteCount),
      b.options!.map((o) => o.voteCount),
    );
    expect(a.totalVotes, b.totalVotes);
  });

  test('Summe liegt zwischen 0 und 30 und ist auf die Antworten verteilt', () {
    for (var i = 0; i < 50; i++) {
      final survey = _parse(_survey('survey-$i', 'multiple'));
      expect(survey.totalVotes, inInclusiveRange(0, kDemoMaxVotes));
      final pending = survey.customOptions
          .firstWhere((o) => o.documentId == 'custom-pending');
      expect(pending.voteCount, 0);
    }
  });

  test('verschiedene Umfragen bekommen verschiedene Zahlen', () {
    final totals = {
      for (var i = 0; i < 20; i++)
        _parse(_survey('survey-$i', 'multiple')).totalVotes,
    };
    expect(totals.length, greaterThan(1));
  });

  test('Ja/Nein: Summe auf JÄP und NÖ verteilt', () {
    for (var i = 0; i < 50; i++) {
      final survey = _parse(_survey('poll-$i', 'yes-no'));
      expect(
        survey.yesVoteCount + survey.noVoteCount,
        inInclusiveRange(0, kDemoMaxVotes),
      );
    }
  });

  test('Wahl: Stimmen landen in electionVoteCount', () {
    final totals = [
      for (var i = 0; i < 20; i++)
        _parse(_survey('election-$i', 'election')).totalVotes,
    ];
    expect(totals.every((t) => t >= 0 && t <= kDemoMaxVotes), isTrue);
    expect(totals.any((t) => t > 0), isTrue);
  });

  test('aktive Umfragen: der Demo-Gast hat nicht abgestimmt', () {
    for (final type in ['multiple', 'yes-no', 'election']) {
      for (var i = 0; i < 20; i++) {
        final survey = _parse(_survey('$type-$i', type));
        expect(survey.hasUserVoted(kDemoGuestUserId), isFalse);
        expect(survey.options?.any((o) => o.currentUserVoted) ?? false,
            isFalse);
      }
    }
  });

  test('abgelaufene Umfragen: genau eine Auswahl des Demo-Gasts', () {
    for (var i = 0; i < 50; i++) {
      final multiple =
          _parse(_survey('multiple-$i', 'multiple', expired: true));
      expect(multiple.getUserVoteCount(kDemoGuestUserId), 1);
      expect(multiple.totalVotes, inInclusiveRange(1, kDemoMaxVotes));

      final poll = _parse(_survey('poll-$i', 'yes-no', expired: true));
      expect(poll.getUserVote(kDemoGuestUserId), isNotNull);
      expect(poll.totalVotes, inInclusiveRange(1, kDemoMaxVotes));

      final election =
          _parse(_survey('election-$i', 'election', expired: true));
      expect(election.options!.where((o) => o.currentUserVoted).length, 1);
    }
  });

  test('Karten-ID: Schein-ID nur für den Demo-Gast bei abgelaufenen', () {
    final active = _parse(_survey('a', 'multiple'));
    final expired = _parse(_survey('b', 'multiple', expired: true));
    expect(surveyCardUserId(expired, userId: null, isDemoGuest: true),
        kDemoGuestUserId);
    expect(surveyCardUserId(active, userId: null, isDemoGuest: true), isNull);
    expect(surveyCardUserId(expired, userId: null, isDemoGuest: false),
        isNull);
    expect(surveyCardUserId(expired, userId: 5, isDemoGuest: true), 5);
  });

  test('keine erfundene Stimme gehört einem echten Nutzer', () {
    final survey = _parse(_survey('abc', 'multiple'));
    expect(survey.hasUserVoted(1), isFalse);
  });
}
