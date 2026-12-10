import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/events/models/event_model.dart';
import 'package:claep/features/home/controllers/home_selectors.dart';
import 'package:claep/features/news/models/news_model.dart';
import 'package:claep/features/surveys/models/survey_model.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/features/tenant/models/tenant_features.dart';

NewsEntry _news(String id, {DateTime? createdAt, DateTime? publishAt}) {
  return NewsEntry(
    documentId: id,
    category: NewsCategory.other,
    title: id,
    createdAt: createdAt ?? DateTime(2026, 1, 1),
    publishAt: publishAt,
  );
}

EventEntry _event(String id, {required DateTime startTime}) {
  return EventEntry(
    id: id.hashCode,
    documentId: id,
    category: EventCategory.other,
    title: id,
    location: 'loc',
    startTime: startTime,
    createdAt: DateTime(2026, 1, 1),
  );
}

SurveyEntry _survey(
  String id, {
  DateTime? createdAt,
  DateTime? publishAt,
  required DateTime expiresAt,
}) {
  return SurveyEntry(
    id: id.hashCode,
    documentId: id,
    title: id,
    expiresAt: expiresAt,
    createdAt: createdAt ?? DateTime(2026, 1, 1),
    publishAt: publishAt,
    type: SurveyType.multiple,
    comments: const [],
  );
}

void main() {
  group('latestNews', () {
    // newest wins via publishAt even though its createdAt is not the latest —
    // proves the selector sorts by effectiveDate (publishAt ?? createdAt).
    final newestNews = _news(
      'newest',
      createdAt: DateTime(2026, 1, 15),
      publishAt: DateTime(2026, 3, 1),
    );
    final midNews = _news('mid', createdAt: DateTime(2026, 2, 1));
    final olderNews = _news('older', createdAt: DateTime(2026, 1, 1));

    test('liefert die 2 mit größtem effectiveDate, absteigend', () {
      final result = latestNews([olderNews, newestNews, midNews]);
      expect(result, [newestNews, midNews]);
    });

    test('liefert bei leerer Liste []', () {
      expect(latestNews([]), isEmpty);
    });

    test('mutiert die Original-Liste nicht', () {
      final input = [olderNews, newestNews, midNews];
      latestNews(input);
      expect(input, [olderNews, newestNews, midNews]);
    });

    test('respektiert count', () {
      final result = latestNews([olderNews, newestNews, midNews], count: 1);
      expect(result, [newestNews]);
    });
  });

  group('upcomingEvents', () {
    final now = DateTime.now();
    final pastEvent = _event(
      'past',
      startTime: now.subtract(const Duration(days: 5)),
    );
    final soonEvent = _event(
      'soon',
      startTime: now.add(const Duration(days: 1)),
    );
    final laterEvent = _event(
      'later',
      startTime: now.add(const Duration(days: 10)),
    );
    final furthestEvent = _event(
      'furthest',
      startTime: now.add(const Duration(days: 30)),
    );

    test('schließt vergangene aus und sortiert startTime aufsteigend', () {
      final result = upcomingEvents([pastEvent, laterEvent, soonEvent]);
      expect(result, [soonEvent, laterEvent]);
    });

    test('liefert höchstens count kommende Events', () {
      final result = upcomingEvents([
        furthestEvent,
        soonEvent,
        laterEvent,
        pastEvent,
      ]);
      expect(result, [soonEvent, laterEvent]);
    });

    test('liefert [] wenn nur vergangene Events', () {
      expect(upcomingEvents([pastEvent]), isEmpty);
    });
  });

  group('latestSurveys', () {
    // Neueste Umfrage ist bereits abgelaufen (Status expired), muss aber
    // trotzdem zuerst kommen — der Selektor ignoriert den Status.
    final expiredButNewest = _survey(
      'expiredNewest',
      createdAt: DateTime(2026, 3, 1),
      expiresAt: DateTime(2026, 1, 1),
    );
    final activeOlder = _survey(
      'activeOlder',
      createdAt: DateTime(2026, 2, 1),
      expiresAt: DateTime(2030, 1, 1),
    );
    final activeOldest = _survey(
      'activeOldest',
      createdAt: DateTime(2026, 1, 1),
      expiresAt: DateTime(2030, 1, 1),
    );

    test('ignoriert Status und sortiert effectiveDate desc', () {
      final result = latestSurveys([
        activeOldest,
        expiredButNewest,
        activeOlder,
      ]);
      expect(result, [expiredButNewest, activeOlder]);
    });

    test('mutiert die Original-Liste nicht', () {
      final input = [activeOldest, expiredButNewest, activeOlder];
      latestSurveys(input);
      expect(input, [activeOldest, expiredButNewest, activeOlder]);
    });
  });

  group('hasHomeContent', () {
    test('wahr, sobald ein Home-Bereich an ist', () {
      for (final feature in [
        TenantFeature.news,
        TenantFeature.shorts,
        TenantFeature.events,
        TenantFeature.surveys,
      ]) {
        expect(hasHomeContent(TenantFeatures({feature})), isTrue,
            reason: feature.name);
      }
    });

    test('falsch, wenn nur Gruppen und Achievements an sind', () {
      expect(
        hasHomeContent(const TenantFeatures(
          {TenantFeature.groups, TenantFeature.achievements},
        )),
        isFalse,
      );
    });
  });
}
