import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/shared/models/notification_model.dart';
import 'package:claep/shared/services/notification_topics.dart';

void main() {
  // Default: news, events and surveys on.
  const allOn = NotificationSettings.defaultSettings();
  bool everything(TenantFeature _) => true;

  test('tenantTopic setzt den Slug davor', () {
    expect(tenantTopic('wolkenheim', NotificationType.news), 'wolkenheim_news');
    expect(
      tenantTopic('deine-gemeinde', NotificationType.surveys),
      'deine-gemeinde_surveys',
    );
  });

  group('topicsToSubscribe', () {
    test('nur Topics mit eigenem Slug', () {
      expect(
        topicsToSubscribe(
          slug: 'wolkenheim',
          settings: allOn,
          isEnabled: everything,
        ),
        ['wolkenheim_news', 'wolkenheim_events', 'wolkenheim_surveys'],
      );
    });

    test('nur aktive Bereiche', () {
      expect(
        topicsToSubscribe(
          slug: 'wolkenheim',
          settings: allOn,
          isEnabled: (f) => f == TenantFeature.events,
        ),
        ['wolkenheim_events'],
      );
    });

    test('nur eingeschaltete Einstellungen', () {
      expect(
        topicsToSubscribe(
          slug: 'wolkenheim',
          settings: allOn.copyWith(newsEnabled: false, surveysEnabled: false),
          isEnabled: everything,
        ),
        ['wolkenheim_events'],
      );
    });

    test('ohne Slug nichts', () {
      expect(
        topicsToSubscribe(slug: null, settings: allOn, isEnabled: everything),
        isEmpty,
      );
    });
  });

  group('staleTopics', () {
    test('alte Topics und abonnierbare Topics, die nicht mehr gewünscht sind',
        () {
      expect(
        staleTopics(slug: 'wolkenheim', wanted: ['wolkenheim_events']),
        ['wolkenheim_news', 'wolkenheim_surveys', ...legacyTopics],
      );
    });

    test('ohne Slug nur die alten Topics', () {
      expect(staleTopics(slug: null, wanted: const []), legacyTopics);
    });
  });

  group('topicsToUnsubscribe', () {
    test('Topics des übergebenen (alten) Slugs plus alte Topics ohne Präfix',
        () {
      expect(topicsToUnsubscribe('wolkenheim'), [
        'wolkenheim_news',
        'wolkenheim_events',
        'wolkenheim_surveys',
        'news',
        'events',
        'surveys',
      ]);
    });

    test('ohne Slug nur die alten Topics', () {
      expect(topicsToUnsubscribe(null), legacyTopics);
    });
  });
}
