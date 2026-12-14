import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/features/auth/controllers/auth_provider.dart';
import 'package:claep/features/tenant/controllers/local_data_reset.dart';
import 'package:claep/features/tenant/controllers/tenant_provider.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Leaving a Gemeinde: an account belongs to exactly one, so the user is
/// logged out and everything the Gemeinde left on the device is removed.
/// The caller restarts the app afterwards (see `AppRestartScope`).
class TenantSwitchService {
  TenantSwitchService({
    required this._logout,
    required this._localDataReset,
    required this._select,
  });

  final Future<void> Function() _logout;
  final LocalDataReset _localDataReset;
  final Future<void> Function(TenantConfig tenant) _select;

  Future<void> leaveCurrentTenant() async {
    // Logout first: it unsubscribes push topics and clears the FCM token in
    // the backend, which needs the tenant and the JWT that are still stored.
    await _logout();
    await _localDataReset.clearAllExceptDeviceSettings();
  }

  /// Leaves the current Gemeinde and chooses [tenant]; the restarted app
  /// opens right in it.
  Future<void> switchTo(TenantConfig tenant) async {
    await leaveCurrentTenant();
    await _select(tenant);
  }
}

final tenantSwitchServiceProvider = Provider<TenantSwitchService>((ref) {
  return TenantSwitchService(
    logout: () => ref.read(authProvider.notifier).logout(),
    localDataReset: LocalDataReset(
      cached: ref.watch(sharedPreferenceProviderGlobal).preferences,
      legacy: SharedPreferences.getInstance,
    ),
    select: (tenant) => ref.read(currentTenantProvider.notifier).select(tenant),
  );
});
