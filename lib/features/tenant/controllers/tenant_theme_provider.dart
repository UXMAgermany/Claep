import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/features/tenant/controllers/tenant_provider.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/shared/theme/tenant_palette.dart';
import 'package:claep/shared/theme/theme.dart';

/// Light and dark Material theme of the current Gemeinde.
@immutable
class TenantThemes {
  const TenantThemes({required this.light, required this.dark});

  final ThemeData light;
  final ThemeData dark;
}

TenantPalette paletteFor(TenantTheme theme) => switch (theme) {
      TenantTheme.claep => TenantPalette.claep,
      TenantTheme.pinkus => TenantPalette.pinkus,
    };

/// Themes of the current Gemeinde; without one (selection screen) claep.
/// Only rebuilds when the theme key changes, not on every tenant refresh.
final tenantThemeProvider = Provider<TenantThemes>((ref) {
  final theme = ref.watch(
    currentTenantProvider.select((t) => t?.theme ?? TenantTheme.claep),
  );
  final palette = paletteFor(theme);
  return TenantThemes(
    light: buildTheme(palette, Brightness.light),
    dark: buildTheme(palette, Brightness.dark),
  );
});
