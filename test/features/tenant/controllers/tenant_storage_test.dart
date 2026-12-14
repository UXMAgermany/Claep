import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/tenant/controllers/tenant_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../../helpers/test_tenant.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferencesWithCache prefs;
  late TenantStorage storage;

  setUp(() async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    prefs = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(),
    );
    storage = TenantStorage(prefs);
  });

  test('ohne gespeicherten Tenant liefert load null', () {
    expect(storage.load(), isNull);
  });

  test('save und load ergeben denselben Tenant', () async {
    await storage.save(testTenant);

    final loaded = storage.load();
    expect(loaded?.slug, testTenant.slug);
    expect(loaded?.cmsUrl, testTenant.cmsUrl);
    expect(loaded?.apiToken, testTenant.apiToken);
  });

  test('kaputtes JSON liefert null statt zu werfen', () async {
    await prefs.setString(TenantStorage.key, '{kein json');

    expect(storage.load(), isNull);
  });

  test('fehlendes Pflichtfeld liefert null statt zu werfen', () async {
    await prefs.setString(TenantStorage.key, '{"slug":"x","name":"X"}');

    expect(storage.load(), isNull);
  });
}
