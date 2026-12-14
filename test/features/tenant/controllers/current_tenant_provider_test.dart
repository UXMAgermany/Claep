import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/tenant/controllers/tenant_provider.dart';
import 'package:claep/features/tenant/controllers/tenant_registry_client.dart';
import 'package:claep/features/tenant/controllers/tenant_storage.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/shared/models/app_exception.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../../helpers/test_tenant.dart';

class _FakeRegistryClient extends TenantRegistryClient {
  _FakeRegistryClient(this._fetch, {this.skippedSlugs = const {}})
      : super(http.Client(), 'http://unused');

  final Future<List<TenantConfig>> Function() _fetch;
  final Set<String> skippedSlugs;

  @override
  Future<TenantRegistry> fetchRegistry() async =>
      (tenants: await _fetch(), skippedSlugs: skippedSlugs);
}

TenantConfig _withCmsUrl(TenantConfig tenant, String cmsUrl) => TenantConfig(
      slug: tenant.slug,
      name: tenant.name,
      cmsUrl: cmsUrl,
      apiToken: tenant.apiToken,
      theme: tenant.theme,
      features: tenant.features,
      isDemo: tenant.isDemo,
    );

TenantConfig _withToken(TenantConfig tenant, String apiToken) => TenantConfig(
      slug: tenant.slug,
      name: tenant.name,
      cmsUrl: tenant.cmsUrl,
      apiToken: apiToken,
      theme: tenant.theme,
      features: tenant.features,
      isDemo: tenant.isDemo,
    );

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

  ProviderContainer createContainer(
    Future<List<TenantConfig>> Function() fetch, {
    Set<String> skippedSlugs = const {},
  }) {
    final container = ProviderContainer(
      overrides: [
        tenantStorageProvider.overrideWithValue(storage),
        tenantRegistryClientProvider.overrideWithValue(
          _FakeRegistryClient(fetch, skippedSlugs: skippedSlugs),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('startet ohne gespeicherten Tenant mit null', () {
    final container = createContainer(() async => []);

    expect(container.read(currentTenantProvider), isNull);
  });

  test('startet sofort mit dem gespeicherten Tenant', () async {
    await storage.save(testTenant);
    final container = createContainer(() async => []);

    expect(container.read(currentTenantProvider)?.slug, testTenant.slug);
  });

  test('select setzt und speichert den Tenant', () async {
    final container = createContainer(() async => []);

    await container.read(currentTenantProvider.notifier).select(testTenant);

    expect(container.read(currentTenantProvider)?.slug, testTenant.slug);
    expect(storage.load()?.slug, testTenant.slug);
  });

  test('Aktualisierung übernimmt geänderte Werte', () async {
    await storage.save(testTenant);
    final container = createContainer(
      () async => [_withToken(testTenant, 'neuer-token')],
    );

    final (:result, :movedTo) = await container
        .read(currentTenantProvider.notifier)
        .refreshFromRegistry();

    expect(result, TenantRefreshResult.updated);
    expect(container.read(currentTenantProvider)?.apiToken, 'neuer-token');
    expect(storage.load()?.apiToken, 'neuer-token');
  });

  test('Tenant fehlt in der geladenen Liste → removed, Zustand bleibt', () async {
    await storage.save(testTenant);
    final container = createContainer(
      () async => [
        TenantConfig(
          slug: 'anderswo',
          name: 'Anderswo',
          cmsUrl: 'http://anderswo',
          apiToken: 'a',
          theme: TenantTheme.claep,
          features: const {},
        ),
      ],
    );

    final (:result, :movedTo) = await container
        .read(currentTenantProvider.notifier)
        .refreshFromRegistry();

    expect(result, TenantRefreshResult.removed);
    expect(container.read(currentTenantProvider)?.slug, testTenant.slug);
  });

  test('leere Liste → failed, gespeicherter Tenant bleibt', () async {
    await storage.save(testTenant);
    final container = createContainer(() async => []);

    final (:result, :movedTo) = await container
        .read(currentTenantProvider.notifier)
        .refreshFromRegistry();

    expect(result, TenantRefreshResult.failed);
    expect(storage.load()?.slug, testTenant.slug);
  });

  test('ungültiger Eintrag des aktuellen Tenants → failed, Tenant bleibt',
      () async {
    await storage.save(testTenant);
    final container = createContainer(
      () async => [
        TenantConfig(
          slug: 'anderswo',
          name: 'Anderswo',
          cmsUrl: 'http://anderswo',
          apiToken: 'a',
          theme: TenantTheme.claep,
          features: const {},
        ),
      ],
      skippedSlugs: {testTenant.slug},
    );

    final (:result, :movedTo) = await container
        .read(currentTenantProvider.notifier)
        .refreshFromRegistry();

    expect(result, TenantRefreshResult.failed);
    expect(storage.load()?.slug, testTenant.slug);
  });

  test('geänderter CMS-Host → moved mit neuer Konfiguration, nichts übernommen',
      () async {
    await storage.save(testTenant);
    final relocated = _withCmsUrl(testTenant, 'https://neu.example');
    final container = createContainer(() async => [relocated]);

    final (:result, :movedTo) = await container
        .read(currentTenantProvider.notifier)
        .refreshFromRegistry();

    expect(result, TenantRefreshResult.moved);
    expect(movedTo?.cmsUrl, 'https://neu.example');
    expect(container.read(currentTenantProvider)?.cmsUrl, testTenant.cmsUrl);
    expect(storage.load()?.cmsUrl, testTenant.cmsUrl);
  });

  test('geänderter Pfad auf demselben Host → updated', () async {
    await storage.save(testTenant);
    final container = createContainer(
      () async => [_withCmsUrl(testTenant, '${testTenant.cmsUrl}/strapi')],
    );

    final (:result, :movedTo) = await container
        .read(currentTenantProvider.notifier)
        .refreshFromRegistry();

    expect(result, TenantRefreshResult.updated);
    expect(movedTo, isNull);
  });

  test('Netzwerkfehler → failed, gespeicherter Tenant bleibt', () async {
    await storage.save(testTenant);
    final container = createContainer(
      () async => throw AppException('offline'),
    );

    final (:result, :movedTo) = await container
        .read(currentTenantProvider.notifier)
        .refreshFromRegistry();

    expect(result, TenantRefreshResult.failed);
    expect(container.read(currentTenantProvider)?.slug, testTenant.slug);
    expect(storage.load()?.slug, testTenant.slug);
  });

  test('ohne Tenant wird nichts geladen', () async {
    var called = false;
    final container = createContainer(() async {
      called = true;
      return [];
    });

    final (:result, :movedTo) = await container
        .read(currentTenantProvider.notifier)
        .refreshFromRegistry();

    expect(result, TenantRefreshResult.noTenant);
    expect(called, isFalse);
  });

  test('Tenant-Wechsel während des Ladens verwirft das Ergebnis', () async {
    await storage.save(testTenant);
    final pending = Completer<List<TenantConfig>>();
    final container = createContainer(() => pending.future);
    final notifier = container.read(currentTenantProvider.notifier);
    final other = TenantConfig(
      slug: 'anderswo',
      name: 'Anderswo',
      cmsUrl: 'http://anderswo',
      apiToken: 'a',
      theme: TenantTheme.claep,
      features: const {},
    );

    final refresh = notifier.refreshFromRegistry();
    await notifier.select(other);
    pending.complete([_withToken(testTenant, 'veraltet')]);

    expect((await refresh).result, TenantRefreshResult.noTenant);
    expect(container.read(currentTenantProvider)?.slug, 'anderswo');
    expect(storage.load()?.slug, 'anderswo');
  });

  test('Tenant-Key während des Ladens entfernt → noTenant, Speicher bleibt leer',
      () async {
    await storage.save(testTenant);
    final pending = Completer<List<TenantConfig>>();
    final container = createContainer(() => pending.future);
    final notifier = container.read(currentTenantProvider.notifier);

    final refresh = notifier.refreshFromRegistry();
    await prefs.remove(TenantStorage.key);
    pending.complete([_withToken(testTenant, 'veraltet')]);

    expect((await refresh).result, TenantRefreshResult.noTenant);
    expect(storage.load(), isNull);
  });

  test('tenantListProvider liefert sortiert, Demo zuletzt', () async {
    final demo = TenantConfig(
      slug: 'deine-gemeinde',
      name: 'Deine Gemeinde',
      cmsUrl: 'http://demo',
      apiToken: 'd',
      theme: TenantTheme.claep,
      features: const {},
      isDemo: true,
    );
    final container = createContainer(() async => [demo, testTenant]);

    final tenants = await container.read(tenantListProvider.future);

    expect(tenants.map((t) => t.slug), [testTenant.slug, 'deine-gemeinde']);
  });
}
