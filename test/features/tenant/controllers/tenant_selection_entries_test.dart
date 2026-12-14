import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/tenant/controllers/tenant_selection_entries.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';

TenantConfig _tenant(String name, {bool isDemo = false}) => TenantConfig(
      slug: name.toLowerCase(),
      name: name,
      cmsUrl: 'http://cms.test',
      apiToken: 't',
      theme: TenantTheme.claep,
      features: const {},
      isDemo: isDemo,
    );

/// Readable form of the entries: `demo:<label>`, `#<letter>`, `<name>`.
List<String> _describe(List<TenantSelectionEntry> entries) => [
      for (final entry in entries)
        switch (entry) {
          TenantSelectionDemo(:final label) => 'demo:$label',
          TenantSelectionLetter(:final letter) => '#$letter',
          TenantSelectionTenant(:final tenant) => tenant.name,
        },
    ];

void main() {
  group('buildTenantSelectionEntries ohne Suche', () {
    test('eine Demo heißt „Demo-Modus“ und steht vorn', () {
      final entries = buildTenantSelectionEntries([
        _tenant('Amtertal'),
        _tenant('Deine Gemeinde', isDemo: true),
      ]);

      expect(_describe(entries), ['demo:Demo-Modus', '#A', 'Amtertal']);
    });

    test('mehrere Demos heißen „Demo - <Name>“', () {
      final entries = buildTenantSelectionEntries([
        _tenant('Musterhausen', isDemo: true),
        _tenant('Deine Gemeinde', isDemo: true),
      ]);

      expect(_describe(entries), [
        'demo:Demo - Deine Gemeinde',
        'demo:Demo - Musterhausen',
      ]);
    });

    test('Gemeinden sortiert, je Anfangsbuchstabe eine Überschrift', () {
      final entries = buildTenantSelectionEntries([
        _tenant('Bahrensburg'),
        _tenant('amtertal'),
        _tenant('Ahrensburg'),
      ]);

      expect(_describe(entries), [
        '#A',
        'Ahrensburg',
        'amtertal',
        '#B',
        'Bahrensburg',
      ]);
    });

    test('Umlaute zählen zum Grundbuchstaben', () {
      final entries = buildTenantSelectionEntries([
        _tenant('Ölsdorf'),
        _tenant('Ostdorf'),
        _tenant('Nordheim'),
      ]);

      expect(_describe(entries), [
        '#N',
        'Nordheim',
        '#O',
        'Ölsdorf',
        'Ostdorf',
      ]);
    });

    test('Ziffern und Sonderzeichen stehen unter „#“', () {
      final entries = buildTenantSelectionEntries([_tenant('1. Dorf')]);

      expect(_describe(entries), ['##', '1. Dorf']);
    });

    test('Suche nur aus Leerzeichen gilt als leer', () {
      final entries = buildTenantSelectionEntries(
        [_tenant('Eutin'), _tenant('Deine Gemeinde', isDemo: true)],
        query: '   ',
      );

      expect(_describe(entries), ['demo:Demo-Modus', '#E', 'Eutin']);
    });
  });

  group('buildTenantSelectionEntries mit Suche', () {
    final tenants = [
      _tenant('Eulertal'),
      _tenant('Eutin'),
      _tenant('Süderbrarup'),
      _tenant('Amtertal'),
      _tenant('Eutopia', isDemo: true),
    ];

    test('trifft den Namensanfang, ohne Buchstaben und ohne Demo', () {
      expect(
        _describe(buildTenantSelectionEntries(tenants, query: 'Eu')),
        ['Eulertal', 'Eutin'],
      );
    });

    test('ignoriert Groß-/Kleinschreibung und Umlaute', () {
      expect(
        _describe(buildTenantSelectionEntries(tenants, query: 'su')),
        ['Süderbrarup'],
      );
      expect(
        _describe(buildTenantSelectionEntries(tenants, query: 'SÜD')),
        ['Süderbrarup'],
      );
    });

    test('trifft nicht mitten im Namen', () {
      expect(buildTenantSelectionEntries(tenants, query: 'tal'), isEmpty);
    });
  });

  test('foldForSearch faltet Umlaute und ß', () {
    expect(foldForSearch('Äußere Öde Über'), 'aussere ode uber');
  });
}
