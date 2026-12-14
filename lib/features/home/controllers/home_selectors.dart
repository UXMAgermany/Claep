import 'package:claep/features/events/models/event_model.dart';
import 'package:claep/features/news/models/news_model.dart';
import 'package:claep/features/surveys/models/survey_model.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/features/tenant/models/tenant_features.dart';

const int kHomePreviewCount = 2;

List<NewsEntry> latestNews(
  List<NewsEntry> all, {
  int count = kHomePreviewCount,
}) {
  final sorted = [...all]
    ..sort((a, b) => b.effectiveDate.compareTo(a.effectiveDate));
  return sorted.take(count).toList();
}

List<EventEntry> upcomingEvents(
  List<EventEntry> all, {
  int count = kHomePreviewCount,
}) {
  final upcoming = all.where((e) => !e.isPast).toList()
    ..sort((a, b) => a.startTime.compareTo(b.startTime));
  return upcoming.take(count).toList();
}

List<SurveyEntry> latestSurveys(
  List<SurveyEntry> all, {
  int count = kHomePreviewCount,
}) {
  final sorted = [...all]
    ..sort((a, b) => b.effectiveDate.compareTo(a.effectiveDate));
  return sorted.take(count).toList();
}

/// Whether Home has any section to show; otherwise it shows the empty state.
bool hasHomeContent(TenantFeatures features) => features.isEnabledAny(const [
      TenantFeature.news,
      TenantFeature.shorts,
      TenantFeature.events,
      TenantFeature.surveys,
    ]);
