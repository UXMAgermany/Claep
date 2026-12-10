import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/tenant/controllers/tenant_features_provider.dart';
import 'package:claep/features/tenant/controllers/tenant_provider.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/features/tenant/models/tenant_features.dart';

import '../../../helpers/test_tenant.dart';

void main() {
  test('liefert die Bereiche des aktuellen Tenants', () {
    final container = ProviderContainer(
      overrides: [
        currentTenantProvider.overrideWithBuild((ref, notifier) => testTenant),
      ],
    );
    addTearDown(container.dispose);

    expect(
      container.read(tenantFeaturesProvider),
      TenantFeatures(testTenant.features),
    );
  });

  test('ohne Tenant ist alles aus', () {
    final container = ProviderContainer(
      overrides: [
        currentTenantProvider.overrideWithBuild((ref, notifier) => null),
      ],
    );
    addTearDown(container.dispose);

    final features = container.read(tenantFeaturesProvider);
    for (final feature in TenantFeature.values) {
      expect(features.isEnabled(feature), isFalse, reason: feature.name);
    }
  });
}
