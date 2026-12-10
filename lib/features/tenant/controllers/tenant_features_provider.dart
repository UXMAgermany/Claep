import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/features/tenant/controllers/tenant_provider.dart';
import 'package:claep/features/tenant/models/tenant_features.dart';

/// Areas the current Gemeinde uses — the only place entries, guards and data
/// loading ask. Without a tenant everything is off.
final tenantFeaturesProvider = Provider<TenantFeatures>((ref) {
  final tenant = ref.watch(currentTenantProvider);
  return TenantFeatures(tenant?.features ?? const {});
});
