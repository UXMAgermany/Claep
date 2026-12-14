import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';

Map<String, dynamic> _json({Map<String, dynamic> overrides = const {}}) => {
      'slug': 'wolkenheim',
      'name': 'Wolkenheim',
      'cmsUrl': 'http://localhost:1340',
      'apiToken': 'token-123',
      'theme': 'pinkus',
      'features': ['news', 'events', 'groups'],
      'isDemo': false,
      ...overrides,
    };

void main() {
  group('TenantConfig.fromJson', () {
    test('liest alle Felder', () {
      final tenant = TenantConfig.fromJson(_json());

      expect(tenant.slug, 'wolkenheim');
      expect(tenant.name, 'Wolkenheim');
      expect(tenant.cmsUrl, 'http://localhost:1340');
      expect(tenant.apiToken, 'token-123');
      expect(tenant.theme, TenantTheme.pinkus);
      expect(tenant.features, {
        TenantFeature.news,
        TenantFeature.events,
        TenantFeature.groups,
      });
      expect(tenant.isDemo, isFalse);
    });

    test('ignoriert unbekannte Feature-Schlüssel', () {
      final tenant = TenantConfig.fromJson(
        _json(overrides: {
          'features': ['news', 'marketplace', 42],
        }),
      );

      expect(tenant.features, {TenantFeature.news});
    });

    test('unbekanntes oder fehlendes Theme wird zu claep', () {
      expect(
        TenantConfig.fromJson(_json(overrides: {'theme': 'neon'})).theme,
        TenantTheme.claep,
      );
      expect(
        TenantConfig.fromJson(_json(overrides: {'theme': null})).theme,
        TenantTheme.claep,
      );
    });

    test('fehlende features ergeben eine leere Menge', () {
      final tenant = TenantConfig.fromJson(_json(overrides: {'features': null}));

      expect(tenant.features, isEmpty);
    });

    test('isDemo ist nur bei true gesetzt', () {
      expect(
        TenantConfig.fromJson(_json(overrides: {'isDemo': true})).isDemo,
        isTrue,
      );
      expect(
        TenantConfig.fromJson(_json(overrides: {'isDemo': null})).isDemo,
        isFalse,
      );
    });

    test('entfernt abschließende Slashes und Leerzeichen aus cmsUrl', () {
      final tenant = TenantConfig.fromJson(
        _json(overrides: {'cmsUrl': ' http://localhost:1340// '}),
      );

      expect(tenant.cmsUrl, 'http://localhost:1340');
    });

    for (final url in [
      'https://cms.example.de',
      'https://cms.example.de/strapi/',
      'http://10.0.2.2:1340',
    ]) {
      test('akzeptiert cmsUrl $url', () {
        expect(
          () => TenantConfig.fromJson(_json(overrides: {'cmsUrl': url})),
          returnsNormally,
        );
      });
    }

    for (final url in [
      'cms.example.de',
      'ftp://cms.example.de',
      'https://',
      'https://cms.example.de?x=1',
      'https://cms.example.de#top',
      'https://cms example.de',
    ]) {
      test('wirft FormatException bei ungültiger cmsUrl $url', () {
        expect(
          () => TenantConfig.fromJson(_json(overrides: {'cmsUrl': url})),
          throwsFormatException,
        );
      });
    }

    test('lehnt mit requireHttps eine http-cmsUrl ab', () {
      expect(
        () => TenantConfig.fromJson(
          _json(overrides: {'cmsUrl': 'http://cms.example.de'}),
          requireHttps: true,
        ),
        throwsFormatException,
      );
    });

    test('akzeptiert mit requireHttps eine https-cmsUrl', () {
      final tenant = TenantConfig.fromJson(
        _json(overrides: {'cmsUrl': 'https://cms.example.de'}),
        requireHttps: true,
      );

      expect(tenant.cmsUrl, 'https://cms.example.de');
    });

    for (final field in ['slug', 'name', 'cmsUrl', 'apiToken']) {
      test('wirft FormatException bei fehlendem $field', () {
        final json = _json()..remove(field);
        expect(() => TenantConfig.fromJson(json), throwsFormatException);
      });

      test('wirft FormatException bei leerem $field', () {
        expect(
          () => TenantConfig.fromJson(_json(overrides: {field: '  '})),
          throwsFormatException,
        );
      });
    }
  });

  test('toJson und fromJson ergeben denselben Tenant', () {
    final original = TenantConfig.fromJson(_json(overrides: {'isDemo': true}));

    final copy = TenantConfig.fromJson(original.toJson());

    expect(copy.slug, original.slug);
    expect(copy.name, original.name);
    expect(copy.cmsUrl, original.cmsUrl);
    expect(copy.apiToken, original.apiToken);
    expect(copy.theme, original.theme);
    expect(copy.features, original.features);
    expect(copy.isDemo, original.isDemo);
  });
}
