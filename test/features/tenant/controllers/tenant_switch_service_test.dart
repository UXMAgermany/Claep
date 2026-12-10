import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/tenant/controllers/local_data_reset.dart';
import 'package:claep/features/tenant/controllers/tenant_switch_service.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('meldet zuerst ab und löscht danach die lokalen Daten', () async {
    SharedPreferences.setMockInitialValues({'themeMode': 'dark', 'x': 'y'});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final cached = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(),
    );
    await cached.setString('currentTenant', '{}');

    final calls = <String>[];
    final service = TenantSwitchService(
      logout: () async {
        // Logout still needs the tenant (backend FCM clear).
        calls.add(cached.containsKey('currentTenant') ? 'logout-mit-tenant' : 'logout-ohne-tenant');
      },
      localDataReset: LocalDataReset(
        cached: cached,
        legacy: SharedPreferences.getInstance,
      ),
      select: (_) async {},
    );

    await service.leaveCurrentTenant();

    expect(calls, ['logout-mit-tenant']);
    expect(cached.containsKey('currentTenant'), isFalse);
    final legacy = await SharedPreferences.getInstance();
    expect(legacy.getKeys(), {'themeMode'});
  });

  test('wählt die neue Gemeinde erst nach dem Verlassen der alten', () async {
    SharedPreferences.setMockInitialValues({});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final cached = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(),
    );
    await cached.setString('currentTenant', '{}');

    final calls = <String>[];
    final service = TenantSwitchService(
      logout: () async => calls.add('logout'),
      localDataReset: LocalDataReset(
        cached: cached,
        legacy: SharedPreferences.getInstance,
      ),
      select: (tenant) async {
        // The old tenant is already gone, so the new one survives the reset.
        calls.add(
          cached.containsKey('currentTenant')
              ? 'select-vor-reset'
              : 'select-${tenant.slug}',
        );
      },
    );

    await service.switchTo(
      const TenantConfig(
        slug: 'eutin',
        name: 'Eutin',
        cmsUrl: 'http://eutin',
        apiToken: 'e',
        theme: TenantTheme.claep,
        features: {},
      ),
    );

    expect(calls, ['logout', 'select-eutin']);
  });
}
