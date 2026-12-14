import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/tenant/controllers/tenant_provider.dart';
import 'package:claep/features/tenant/controllers/tenant_theme_provider.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';

TenantConfig _tenant(TenantTheme theme) => TenantConfig(
      slug: 'x',
      name: 'X',
      cmsUrl: 'http://cms.test',
      apiToken: 't',
      theme: theme,
      features: const {},
    );

class _SwitchableTenant extends CurrentTenantNotifier {
  _SwitchableTenant(this._initial);
  final TenantConfig? _initial;

  @override
  TenantConfig? build() => _initial;

  void set(TenantConfig? tenant) => state = tenant;
}

void main() {
  test('ohne Tenant: claep (Auswahl-Screen)', () {
    final container = ProviderContainer(
      overrides: [
        currentTenantProvider.overrideWithBuild((ref, notifier) => null),
      ],
    );
    addTearDown(container.dispose);

    final themes = container.read(tenantThemeProvider);
    expect(themes.light.colorScheme.primary, const Color(0xFF4B6EE3));
    expect(themes.dark.colorScheme.brightness, Brightness.dark);
  });

  test('pinkus-Tenant bekommt pinkus', () {
    final container = ProviderContainer(
      overrides: [
        currentTenantProvider.overrideWithBuild(
          (ref, notifier) => _tenant(TenantTheme.pinkus),
        ),
      ],
    );
    addTearDown(container.dispose);

    expect(
      container.read(tenantThemeProvider).light.colorScheme.primary,
      const Color(0xFFBC004F),
    );
  });

  test('Theme-Wechsel bei der Aktualisierung färbt um', () {
    final container = ProviderContainer(
      overrides: [
        currentTenantProvider.overrideWith(
          () => _SwitchableTenant(_tenant(TenantTheme.claep)),
        ),
      ],
    );
    addTearDown(container.dispose);

    final before = container.read(tenantThemeProvider);
    (container.read(currentTenantProvider.notifier) as _SwitchableTenant)
        .set(_tenant(TenantTheme.pinkus));
    final after = container.read(tenantThemeProvider);

    expect(before.light.colorScheme.primary, const Color(0xFF4B6EE3));
    expect(after.light.colorScheme.primary, const Color(0xFFBC004F));
  });

  test('gleiches Theme: keine neuen ThemeData-Objekte', () {
    final container = ProviderContainer(
      overrides: [
        currentTenantProvider.overrideWith(
          () => _SwitchableTenant(_tenant(TenantTheme.claep)),
        ),
      ],
    );
    addTearDown(container.dispose);

    final before = container.read(tenantThemeProvider);
    (container.read(currentTenantProvider.notifier) as _SwitchableTenant)
        .set(_tenant(TenantTheme.claep));
    expect(identical(container.read(tenantThemeProvider), before), isTrue);
  });
}
