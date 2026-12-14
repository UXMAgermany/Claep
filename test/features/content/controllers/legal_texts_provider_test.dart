import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:claep/features/content/controllers/help_provider.dart';
import 'package:claep/features/tenant/controllers/tenant_provider.dart';
import 'package:claep/features/tenant/controllers/tenant_storage.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/shared/controllers/session_manager.dart';
import 'package:claep/shared/services/api_client.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../../helpers/test_tenant.dart';

const _demo = TenantConfig(
  slug: 'deine-gemeinde',
  name: 'Deine Gemeinde',
  cmsUrl: 'http://demo.test',
  apiToken: 'demo-token',
  theme: TenantTheme.claep,
  features: {},
  isDemo: true,
);

/// Answers every request with a text naming the host it went to.
final _requestedHosts = <String>[];
final _mockHttp = MockClient((request) async {
  _requestedHosts.add(request.url.host);
  return http.Response(
    jsonEncode({
      'data': {'text': 'Text von ${request.url.host}'},
    }),
    200,
  );
});

late TenantStorage _storage;

ProviderContainer _container({required List<TenantConfig> registry}) {
  final container = ProviderContainer(
    overrides: [
      tenantStorageProvider.overrideWithValue(_storage),
      tenantListProvider.overrideWith((ref) async => registry),
      legalTextsClientProvider.overrideWith(
        (ref) => StrapiClient(
          _mockHttp,
          SessionManager(),
          () => ref.read(legalTextsTenantProvider),
        ),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    _storage = TenantStorage(
      await SharedPreferencesWithCache.create(
        cacheOptions: const SharedPreferencesWithCacheOptions(),
      ),
    );
    _requestedHosts.clear();
  });

  test('ohne Gemeinde: die Demo-Gemeinde aus der Registry', () async {
    final container = _container(registry: [testTenant, _demo]);
    await container.read(tenantListProvider.future);

    expect(container.read(legalTextsTenantProvider), _demo);
  });

  test('ohne Gemeinde und ohne Demo: keine', () async {
    final container = _container(registry: [testTenant]);
    await container.read(tenantListProvider.future);

    expect(container.read(legalTextsTenantProvider), isNull);
  });

  test('mit Gemeinde: die Gemeinde, auch wenn es eine Demo gibt', () async {
    final container = _container(registry: [testTenant, _demo]);
    await container.read(tenantListProvider.future);
    await container.read(currentTenantProvider.notifier).select(testTenant);

    expect(container.read(legalTextsTenantProvider), testTenant);
  });

  test('nach der Gemeindewahl lädt das Impressum neu', () async {
    final container = _container(registry: [testTenant, _demo]);
    container.listen(imprintProvider, (_, _) {});
    await container.read(tenantListProvider.future);

    expect(
      (await container.read(imprintProvider.future)).text,
      'Text von demo.test',
    );

    await container.read(currentTenantProvider.notifier).select(testTenant);

    expect(
      (await container.read(imprintProvider.future)).text,
      'Text von cms.test',
    );
    expect(_requestedHosts, ['demo.test', 'cms.test']);
  });

  test('Datenschutz kommt ohne Gemeinde ebenfalls aus der Demo', () async {
    final container = _container(registry: [_demo]);
    await container.read(tenantListProvider.future);

    expect(
      (await container.read(privacyPolicyProvider.future)).text,
      'Text von demo.test',
    );
  });
}
