import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:claep/features/tenant/controllers/tenant_registry_client.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/shared/models/app_exception.dart';

Map<String, dynamic> _tenantJson(String slug, {bool isDemo = false}) => {
      'slug': slug,
      'name': slug[0].toUpperCase() + slug.substring(1),
      'cmsUrl': 'http://localhost:1340',
      'apiToken': 'token-$slug',
      'theme': 'claep',
      'features': ['news'],
      'isDemo': isDemo,
    };

TenantConfig _tenant(String name, {bool isDemo = false}) => TenantConfig(
      slug: name.toLowerCase(),
      name: name,
      cmsUrl: 'http://cms',
      apiToken: 't',
      theme: TenantTheme.claep,
      features: const {},
      isDemo: isDemo,
    );

void main() {
  group('TenantRegistryClient.fetchTenants', () {
    test('ruft /api/tenants an der Zentrale ohne Authorization auf', () async {
      late http.Request captured;
      final client = TenantRegistryClient(
        MockClient((request) async {
          captured = request;
          return http.Response(jsonEncode({'data': []}), 200);
        }),
        'http://localhost:1339',
      );

      await client.fetchTenants();

      expect(captured.url.toString(), 'http://localhost:1339/api/tenants');
      expect(captured.headers.containsKey('Authorization'), isFalse);
    });

    test('liefert die Tenants aus data', () async {
      final client = TenantRegistryClient(
        MockClient((_) async => http.Response(
              jsonEncode({
                'data': [_tenantJson('wolkenheim'), _tenantJson('demo', isDemo: true)],
              }),
              200,
            )),
        'http://localhost:1339',
      );

      final tenants = await client.fetchTenants();

      expect(tenants.map((t) => t.slug), ['wolkenheim', 'demo']);
    });

    test('überspringt fehlerhafte Einträge', () async {
      final broken = _tenantJson('kaputt')..remove('cmsUrl');
      final client = TenantRegistryClient(
        MockClient((_) async => http.Response(
              jsonEncode({
                'data': [broken, 'kein-objekt', _tenantJson('wolkenheim')],
              }),
              200,
            )),
        'http://localhost:1339',
      );

      final tenants = await client.fetchTenants();

      expect(tenants.map((t) => t.slug), ['wolkenheim']);
    });

    test('meldet die Slugs übersprungener Einträge', () async {
      final broken = _tenantJson('kaputt')..remove('apiToken');
      final client = TenantRegistryClient(
        MockClient((_) async => http.Response(
              jsonEncode({
                'data': [broken, 'kein-objekt', _tenantJson('wolkenheim')],
              }),
              200,
            )),
        'http://localhost:1339',
      );

      final registry = await client.fetchRegistry();

      expect(registry.tenants.map((t) => t.slug), ['wolkenheim']);
      expect(registry.skippedSlugs, {'kaputt'});
    });

    test('wirft ohne Registry-URL, ohne einen Request zu senden', () async {
      var called = false;
      final client = TenantRegistryClient(
        MockClient((_) async {
          called = true;
          return http.Response(jsonEncode({'data': []}), 200);
        }),
        '',
      );

      await expectLater(client.fetchTenants(), throwsA(isA<AppException>()));
      expect(called, isFalse);
    });

    test('verlangt https, wenn requireHttps gesetzt ist', () async {
      var called = false;
      final client = TenantRegistryClient(
        MockClient((_) async {
          called = true;
          return http.Response(jsonEncode({'data': []}), 200);
        }),
        'http://registry.example',
        requireHttps: true,
      );

      await expectLater(client.fetchTenants(), throwsA(isA<AppException>()));
      expect(called, isFalse);
    });

    test('lehnt mit requireHttps http-Tenants als ungültig ab', () async {
      final secure = _tenantJson('sicher')..['cmsUrl'] = 'https://cms.example';
      final client = TenantRegistryClient(
        MockClient((_) async => http.Response(
              jsonEncode({
                'data': [_tenantJson('klartext'), secure],
              }),
              200,
            )),
        'https://registry.example',
        requireHttps: true,
      );

      final registry = await client.fetchRegistry();

      expect(registry.tenants.map((t) => t.slug), ['sicher']);
      expect(registry.skippedSlugs, {'klartext'});
    });

    test('wirft AppException bei Status ungleich 200', () async {
      final client = TenantRegistryClient(
        MockClient((_) async => http.Response('Not Found', 404)),
        'http://localhost:1339',
      );

      expect(client.fetchTenants(), throwsA(isA<AppException>()));
    });

    test('wirft AppException bei unlesbarer Antwort', () async {
      final client = TenantRegistryClient(
        MockClient((_) async => http.Response('<html>', 200)),
        'http://localhost:1339',
      );

      expect(client.fetchTenants(), throwsA(isA<AppException>()));
    });

    test('wirft AppException bei Netzwerkfehler', () async {
      final client = TenantRegistryClient(
        MockClient((_) async => throw const SocketException('offline')),
        'http://localhost:1339',
      );

      expect(client.fetchTenants(), throwsA(isA<AppException>()));
    });
  });

  test('sortTenantsForSelection sortiert nach Name, Demo zuletzt', () {
    final sorted = sortTenantsForSelection([
      _tenant('Deine Gemeinde', isDemo: true),
      _tenant('wolkenheim'),
      _tenant('Abendrot'),
    ]);

    expect(sorted.map((t) => t.name), ['Abendrot', 'wolkenheim', 'Deine Gemeinde']);
  });
}
