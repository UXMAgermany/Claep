import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/achievements/controllers/scan_handler.dart';
import 'package:claep/shared/services/deep_link_service.dart';

void main() {
  group('scanSlugFromRaw', () {
    test('extracts slug from an https url', () {
      expect(
        scanSlugFromRaw('https://app.example/scan/basketball'),
        'basketball',
      );
    });

    test('strips query, fragment and trailing slash', () {
      expect(scanSlugFromRaw('https://app.example/scan/fussball?x=1'), 'fussball');
      expect(scanSlugFromRaw('https://app.example/scan/spraywand/'), 'spraywand');
      expect(scanSlugFromRaw('https://app.example/scan/pumptrack#f'), 'pumptrack');
    });

    test('returns null for unrelated strings', () {
      expect(scanSlugFromRaw('https://app.example/news/1'), isNull);
      expect(scanSlugFromRaw('hello world'), isNull);
      expect(scanSlugFromRaw(null), isNull);
    });
  });

  group('scanTenantSlugFromRaw', () {
    test('reads the Gemeinde from a printed code', () {
      expect(
        scanTenantSlugFromRaw('https://app.example/scan/basketball?t=wolkenheim'),
        'wolkenheim',
      );
    });

    test('returns null for old codes and non-URL strings', () {
      expect(scanTenantSlugFromRaw('https://app.example/scan/basketball'), isNull);
      expect(scanTenantSlugFromRaw('https://app.example/scan/basketball?t='), isNull);
      expect(scanTenantSlugFromRaw('hello world'), isNull);
      expect(scanTenantSlugFromRaw(null), isNull);
    });
  });

  group('DeepLinkService.parseScanSlug', () {
    final service = DeepLinkService();

    test('parses custom scheme claep://scan/<slug>', () {
      expect(
        service.parseScanSlug(Uri.parse('claep://scan/callisthenics')),
        'callisthenics',
      );
    });

    test('parses https .../scan/<slug>', () {
      expect(
        service.parseScanSlug(Uri.parse('https://app.example/scan/pumptrack')),
        'pumptrack',
      );
    });

    test('returns null without a scan segment', () {
      expect(service.parseScanSlug(Uri.parse('claep://news/1')), isNull);
      expect(service.parseScanSlug(Uri.parse('https://app.example/x')), isNull);
    });
  });
}
