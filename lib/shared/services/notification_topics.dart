import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/shared/models/notification_model.dart';

/// Push topics are per Gemeinde: `<slug>_<area>`. The CMS builds the same
/// name from its `TENANT_SLUG`, so both must match the registry slug.
String tenantTopic(String slug, NotificationType type) =>
    '${slug}_${type.name}';

/// Topics of the app before Phase 5, without a prefix. Unsubscribed on every
/// (un)subscribe so updated devices end up clean; remove once no device has
/// them anymore.
const List<String> legacyTopics = ['news', 'events', 'surveys'];

/// Area that gates each topic. Shorts have no own topic, the CMS sends them
/// to the news topic.
const _topicFeatures = {
  NotificationType.news: TenantFeature.news,
  NotificationType.events: TenantFeature.events,
  NotificationType.surveys: TenantFeature.surveys,
};

List<String> topicsToSubscribe({
  required String? slug,
  required NotificationSettings settings,
  required bool Function(TenantFeature feature) isEnabled,
}) {
  if (slug == null) return const [];
  final wanted = {
    NotificationType.news: settings.newsEnabled,
    NotificationType.events: settings.eventsEnabled,
    NotificationType.surveys: settings.surveysEnabled,
  };
  return [
    for (final MapEntry(key: type, value: feature) in _topicFeatures.entries)
      if (wanted[type]! && isEnabled(feature)) tenantTopic(slug, type),
  ];
}

/// [slug] is the Gemeinde being left — read it before the tenant is cleared.
List<String> topicsToUnsubscribe(String? slug) => [
      if (slug != null)
        for (final type in _topicFeatures.keys) tenantTopic(slug, type),
      ...legacyTopics,
    ];

/// Topics to drop before subscribing to [wanted]: the legacy ones and those
/// of areas or settings that were switched off — FCM keeps subscriptions on
/// the device until they are removed.
List<String> staleTopics({
  required String? slug,
  required List<String> wanted,
}) =>
    [
      for (final topic in topicsToUnsubscribe(slug))
        if (!wanted.contains(topic)) topic,
    ];
