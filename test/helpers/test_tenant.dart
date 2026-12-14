import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:claep/features/tenant/controllers/tenant_features_provider.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/features/tenant/models/tenant_features.dart';

/// Tenant für Tests, die einen gewählten Tenant brauchen.
const testTenant = TenantConfig(
  slug: 'testdorf',
  name: 'Testdorf',
  cmsUrl: 'http://cms.test',
  apiToken: 'test-app-token',
  theme: TenantTheme.claep,
  features: {
    TenantFeature.news,
    TenantFeature.events,
    TenantFeature.surveys,
    TenantFeature.shorts,
    TenantFeature.groups,
    TenantFeature.achievements,
  },
);

/// Demo-Tenant für Tests der Gast-Sicht.
const testDemoTenant = TenantConfig(
  slug: 'deine-gemeinde',
  name: 'Deine Gemeinde',
  cmsUrl: 'http://cms.test',
  apiToken: 'test-app-token',
  theme: TenantTheme.claep,
  features: {
    TenantFeature.news,
    TenantFeature.events,
    TenantFeature.surveys,
    TenantFeature.shorts,
    TenantFeature.groups,
    TenantFeature.achievements,
  },
  isDemo: true,
);

/// Override for widget tests that only care about which areas are on.
Override featuresOverride(Set<TenantFeature> enabled) =>
    tenantFeaturesProvider.overrideWithValue(TenantFeatures(enabled));
