import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/features/tenant/models/tenant_features.dart';

void main() {
  const newsAndEvents =
      TenantFeatures({TenantFeature.news, TenantFeature.events});

  test('isEnabled kennt nur die freigeschalteten Bereiche', () {
    expect(newsAndEvents.isEnabled(TenantFeature.news), isTrue);
    expect(newsAndEvents.isEnabled(TenantFeature.groups), isFalse);
  });

  test('isEnabledAny ist wahr, sobald einer der Bereiche an ist', () {
    expect(
      newsAndEvents.isEnabledAny([TenantFeature.surveys, TenantFeature.events]),
      isTrue,
    );
    expect(
      newsAndEvents.isEnabledAny([TenantFeature.surveys, TenantFeature.shorts]),
      isFalse,
    );
  });

  test('removedIn liefert die Bereiche, die im neuen Stand fehlen', () {
    const next = TenantFeatures({TenantFeature.news, TenantFeature.groups});
    expect(newsAndEvents.removedIn(next), {TenantFeature.events});
    expect(next.removedIn(next), isEmpty);
  });

  test('gleiche Bereiche sind gleich, unabhängig von der Reihenfolge', () {
    expect(
      const TenantFeatures({TenantFeature.events, TenantFeature.news}),
      newsAndEvents,
    );
    expect(
      const TenantFeatures({TenantFeature.events, TenantFeature.news}).hashCode,
      newsAndEvents.hashCode,
    );
  });
}
