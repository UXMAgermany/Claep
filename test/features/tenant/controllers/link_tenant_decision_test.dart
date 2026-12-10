import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/tenant/controllers/link_tenant_decision.dart';

void main() {
  group('decideLinkTenant', () {
    test('t gleich aktuellem Tenant → öffnen', () {
      expect(
        decideLinkTenant(linkSlug: 'wolkenheim', currentSlug: 'wolkenheim'),
        LinkTenantDecision.open,
      );
    });

    test('kein t, Tenant gewählt → öffnen (alte Links)', () {
      expect(
        decideLinkTenant(linkSlug: null, currentSlug: 'wolkenheim'),
        LinkTenantDecision.open,
      );
    });

    test('t anders → Hinweis, kein Wechsel', () {
      expect(
        decideLinkTenant(linkSlug: 'wolkenheim', currentSlug: 'deine-gemeinde'),
        LinkTenantDecision.otherTenant,
      );
    });

    test('kein Tenant gewählt, t gesetzt → Gemeinde wählen', () {
      expect(
        decideLinkTenant(linkSlug: 'wolkenheim', currentSlug: null),
        LinkTenantDecision.chooseTenant,
      );
    });

    test('kein Tenant gewählt, kein t → verwerfen', () {
      expect(
        decideLinkTenant(linkSlug: null, currentSlug: null),
        LinkTenantDecision.ignore,
      );
    });
  });

  test('otherTenantMessage nennt die aktuelle Gemeinde und den Weg zum Wechsel',
      () {
    expect(
      otherTenantMessage('Wolkenheim'),
      'Dieser Inhalt gehört zu einer anderen Gemeinde. '
      'Du bist gerade in der Gemeinde „Wolkenheim“. '
      'Wechseln kannst du in den Einstellungen unter „Andere Gemeinde auswählen“.',
    );
  });
}
