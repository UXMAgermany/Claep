import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/events/data/demo_events.dart';
import 'package:claep/features/events/models/event_model.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';
import 'package:claep/shared/utils/media_url.dart';

/// Minimal demo data, independent of the content of the real asset file.
String _fixture() => jsonEncode({
  'savedEvents': [
    {'id': -2},
  ],
  'events': [
    {
      'id': -1,
      'documentId': 'demo-a',
      'category': 'gaming',
      'title': 'A',
      'location': 'Ort',
      'startsInDays': 14,
      'startsAtHour': 16,
      'image': {'url': 'assets/demo/a.jpg'},
      'participants': [
        {'id': kDemoGuestUserId},
      ],
    },
    {
      'id': -2,
      'documentId': 'demo-b',
      'category': 'other',
      'title': 'B',
      'location': 'Ort',
      'startsInDays': 7,
      'startsAtHour': 19,
      'participants': [],
    },
  ],
});

void main() {
  final now = DateTime(2026, 10, 20, 9, 30);

  group('parseDemoEvents', () {
    final demo = parseDemoEvents(_fixture(), now: now);
    EventEntry byId(int id) => demo.events.firstWhere((e) => e.id == id);

    test('Termin aus startsInDays/startsAtHour, relativ zu jetzt', () {
      expect(byId(-1).startTime.toLocal(), DateTime(2026, 11, 3, 16));
      expect(byId(-2).startTime.toLocal(), DateTime(2026, 10, 27, 19));
    });

    test('savedEvents und Zusage des Gasts', () {
      expect(demo.savedEventIds, {-2});
      expect(byId(-1).isUserParticipating('$kDemoGuestUserId'), isTrue);
      expect(byId(-2).isUserParticipating('$kDemoGuestUserId'), isFalse);
    });

    test('App-Bild bleibt ein Asset-Pfad', () {
      expect(byId(-1).imageUrl, 'assets/demo/a.jpg');
      expect(byId(-2).imageUrl, isNull);
    });
  });

  group('isDemoEventId', () {
    test('Demo-Events erkennt man am Präfix', () {
      expect(isDemoEventId('demo-a'), isTrue);
      expect(isDemoEventId('abc123xyz'), isFalse);
    });
  });

  group('filterDemoEvents', () {
    final events = parseDemoEvents(_fixture(), now: now).events;

    test('ohne Filter alle', () {
      expect(
        filterDemoEvents(events, categories: {}, groupDocumentId: null),
        hasLength(2),
      );
    });

    test('Kategorie-Filter wie im CMS', () {
      final gaming = filterDemoEvents(
        events,
        categories: {EventCategory.gaming},
        groupDocumentId: null,
      );
      expect(gaming.map((e) => e.id), [-1]);
    });

    test('bei Gruppen-Filter keine', () {
      expect(
        filterDemoEvents(events, categories: {}, groupDocumentId: 'g1'),
        isEmpty,
      );
    });
  });

  // Content of assets/demo/events.json may change freely; these only catch
  // mistakes that break the demo.
  group('assets/demo/events.json', () {
    final demo = parseDemoEvents(
      File(kDemoEventsAsset).readAsStringSync(),
      now: now,
    );

    test('Bilder existieren', () {
      for (final event in demo.events) {
        final url = event.imageUrl;
        if (url == null) continue;
        expect(isAssetImage(url), isTrue, reason: event.title);
        expect(File(url).existsSync(), isTrue, reason: url);
      }
    });

    test('alle documentIds tragen das Demo-Präfix', () {
      for (final event in demo.events) {
        expect(
          isDemoEventId(event.documentId),
          isTrue,
          reason: event.documentId,
        );
      }
    });

    test('savedEvents zeigen auf vorhandene Events', () {
      final ids = demo.events.map((e) => e.id).toSet();
      expect(ids.containsAll(demo.savedEventIds), isTrue);
    });

    test('„Gemerkt“ und „Zugesagt“ sind nicht leer', () {
      expect(demo.savedEventIds, isNotEmpty);
      expect(
        demo.events.any((e) => e.isUserParticipating('$kDemoGuestUserId')),
        isTrue,
      );
    });

    test('alle Termine liegen in der Zukunft', () {
      for (final event in demo.events) {
        expect(event.startTime.isAfter(now), isTrue, reason: event.title);
      }
    });
  });
}
