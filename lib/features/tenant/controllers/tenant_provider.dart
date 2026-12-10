import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:claep/features/tenant/controllers/tenant_registry_client.dart';
import 'package:claep/features/tenant/controllers/tenant_storage.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/main.dart';
import 'package:claep/shared/utils/env_config.dart';

final tenantStorageProvider = Provider<TenantStorage>((ref) {
  final prefs = ref.watch(sharedPreferenceProviderGlobal);
  return TenantStorage(prefs.preferences);
});

final tenantRegistryClientProvider = Provider<TenantRegistryClient>((ref) {
  return TenantRegistryClient(http.Client(), EnvConfig.tenantRegistryUrl);
});

/// Tenants for the selection screen, already in display order.
final tenantListProvider = FutureProvider.autoDispose<List<TenantConfig>>((
  ref,
) async {
  final tenants = await ref.watch(tenantRegistryClientProvider).fetchTenants();
  return sortTenantsForSelection(tenants);
});

/// Message for the selection screen after the app left a Gemeinde on its own
/// (e.g. the Gemeinde was removed). Overridden by the app restart.
final tenantNoticeProvider = Provider<String?>((ref) => null);

enum TenantRefreshResult { noTenant, updated, removed, moved, failed }

/// [movedTo] is the new configuration when [result] is
/// [TenantRefreshResult.moved], otherwise null.
typedef TenantRefresh = ({TenantRefreshResult result, TenantConfig? movedTo});

/// The chosen Gemeinde — the only place in the app that knows it.
final currentTenantProvider =
    NotifierProvider<CurrentTenantNotifier, TenantConfig?>(
  CurrentTenantNotifier.new,
);

class CurrentTenantNotifier extends Notifier<TenantConfig?> {
  @override
  TenantConfig? build() => ref.watch(tenantStorageProvider).load();

  Future<void> select(TenantConfig tenant) async {
    await ref.read(tenantStorageProvider).save(tenant);
    state = tenant;
  }

  /// Reloads the tenant list and takes over changed values of the current
  /// tenant. [TenantRefreshResult.removed] is only returned when the list was
  /// loaded successfully and lists other tenants — a network error, an empty
  /// list or an invalid entry never removes the tenant.
  ///
  /// A new CMS host is not taken over: the stored JWT belongs to the old one,
  /// so the caller logs out first and then selects
  /// [TenantRefresh.movedTo] ([TenantRefreshResult.moved]).
  Future<TenantRefresh> refreshFromRegistry() async {
    const noTenant = (result: TenantRefreshResult.noTenant, movedTo: null);
    const failed = (result: TenantRefreshResult.failed, movedTo: null);

    final current = state;
    if (current == null) return noTenant;

    final TenantRegistry registry;
    try {
      registry = await ref.read(tenantRegistryClientProvider).fetchRegistry();
    } catch (e) {
      debugPrint('[Tenant] background refresh failed, keeping tenant: $e');
      return failed;
    }

    // The tenant changed while loading — the result is outdated.
    if (state?.slug != current.slug) return noTenant;

    final fresh =
        registry.tenants.where((t) => t.slug == current.slug).firstOrNull;
    if (fresh == null) {
      // An empty list or an invalid entry is a registry maintenance error,
      // not a removal; leaving would log out every user of the Gemeinde.
      if (registry.tenants.isEmpty ||
          registry.skippedSlugs.contains(current.slug)) {
        debugPrint('[Tenant] tenant missing or invalid in registry, keeping it');
        return failed;
      }
      return (result: TenantRefreshResult.removed, movedTo: null);
    }

    // A switch may have cleared the stored tenant meanwhile; don't write the
    // old one back.
    if (ref.read(tenantStorageProvider).load()?.slug != current.slug) {
      return noTenant;
    }

    if (Uri.parse(fresh.cmsUrl).origin != Uri.parse(current.cmsUrl).origin) {
      return (result: TenantRefreshResult.moved, movedTo: fresh);
    }

    await select(fresh);
    return (result: TenantRefreshResult.updated, movedTo: null);
  }
}
