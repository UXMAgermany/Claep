import 'dart:convert';

import 'package:claep/features/events/models/event_model.dart';

/// Events of the demo guest: shown under „Alle", „Gemerkt" and „Zugesagt".
/// The CMS can't provide the guest's part: without a JWT it sends no
/// participants, and the guest has no user with `savedEvents`. Events are in
/// CMS format; the guest's participation is `kDemoGuestUserId`.
const String kDemoEventsAsset = 'assets/demo/events.json';

typedef DemoEvents = ({List<EventEntry> events, Set<int> savedEventIds});

const DemoEvents kNoDemoEvents = (events: [], savedEventIds: {});

/// Demo events exist only in [kDemoEventsAsset], not in the CMS, so they
/// must not be fetched from there.
bool isDemoEventId(String documentId) => documentId.startsWith('demo-');

/// Parses [kDemoEventsAsset]. Instead of `startTime` each event has
/// `startsInDays`/`startsAtHour` (demo-only fields), counted from [now], so
/// the events never lie in the past. `savedEvents` is shaped like the user
/// field of the same name.
DemoEvents parseDemoEvents(String source, {required DateTime now}) {
  final json = jsonDecode(source) as Map<String, dynamic>;
  return (
    events: [
      for (final item in json['events'] as List<dynamic>)
        _parseEvent(item as Map<String, dynamic>, now),
    ],
    savedEventIds: {
      for (final saved in json['savedEvents'] as List<dynamic>)
        (saved as Map<String, dynamic>)['id'] as int,
    },
  );
}

EventEntry _parseEvent(Map<String, dynamic> json, DateTime now) {
  final start = DateTime(
    now.year,
    now.month,
    now.day + (json['startsInDays'] as int),
    json['startsAtHour'] as int,
  );
  return EventEntry.fromJson({
    ...json,
    'startTime': start.toUtc().toIso8601String(),
    'createdAt': now.toUtc().toIso8601String(),
  }, '');
}

/// Demo events that match the filters of „Alle": a category filter as the CMS
/// would apply it, and none while a group is filtered, as they belong to no
/// group.
List<EventEntry> filterDemoEvents(
  List<EventEntry> events, {
  required Set<EventCategory> categories,
  required String? groupDocumentId,
}) {
  if (groupDocumentId != null) return const [];
  return [
    for (final event in events)
      if (categories.isEmpty || categories.contains(event.category)) event,
  ];
}
