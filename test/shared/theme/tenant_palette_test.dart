import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/shared/theme/palette_colors.dart';
import 'package:claep/shared/theme/tenant_palette.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

/// Content-on-surface pairs every palette must keep at WCAG AA (4.5:1).
Map<String, (Color, Color)> _pairs(PaletteColors c) => {
      'onPrimary/primary': (c.onPrimary, c.primary),
      'onPrimaryContainer/primaryContainer':
          (c.onPrimaryContainer, c.primaryContainer),
      'onSecondary/secondary': (c.onSecondary, c.secondary),
      'onSecondaryContainer/secondaryContainer':
          (c.onSecondaryContainer, c.secondaryContainer),
      'onSurface/surface': (c.onSurface, c.surface),
      'onSurfaceVariant/surface': (c.onSurfaceVariant, c.surface),
      'onSurfaceSecondary/surface': (c.onSurfaceSecondary, c.surface),
      'onError/error': (c.onError, c.error),
      'onErrorContainer/errorContainer': (c.onErrorContainer, c.errorContainer),
      'onTertiaryContainer/tertiaryContainer':
          (c.onTertiaryContainer, c.tertiaryContainer),
    };

Map<String, Color> _roles(PaletteColors c) => {
      'primaryContainer': c.primaryContainer,
      'onPrimaryContainer': c.onPrimaryContainer,
      'secondary': c.secondary,
      'onSecondary': c.onSecondary,
      'secondaryContainer': c.secondaryContainer,
      'onSecondaryContainer': c.onSecondaryContainer,
      'tertiaryContainer': c.tertiaryContainer,
      'onTertiaryContainer': c.onTertiaryContainer,
      'onSurface': c.onSurface,
      'onSurfaceVariant': c.onSurfaceVariant,
      'outline': c.outline,
      'outlineVariant': c.outlineVariant,
      'inverseSurface': c.inverseSurface,
      'inversePrimary': c.inversePrimary,
      'surfaceBright': c.surfaceBright,
      'surfaceContainerLowest': c.surfaceContainerLowest,
      'surfaceContainer': c.surfaceContainer,
      'surfaceContainerHigh': c.surfaceContainerHigh,
      'surfaceContainerHighest': c.surfaceContainerHighest,
    };

void main() {
  const palettes = {
    'claep': TenantPalette.claep,
    'pinkus': TenantPalette.pinkus,
  };

  for (final MapEntry(key: name, value: palette) in palettes.entries) {
    for (final (mode, colors) in [('hell', palette.light), ('dunkel', palette.dark)]) {
      test('$name $mode: Kontrast ≥ 4.5:1', () {
        for (final MapEntry(key: pair, value: (fg, bg)) in _pairs(colors).entries) {
          expect(_contrast(fg, bg), greaterThanOrEqualTo(4.5), reason: pair);
        }
      });
    }

    test('$name: weißer Text auf dem Banner (primaryFixed) ≥ 4.5:1', () {
      expect(
        _contrast(Colors.white, palette.light.primaryFixed),
        greaterThanOrEqualTo(4.5),
      );
    });
  }

  test('claep übernimmt die heutigen Werte', () {
    expect(TenantPalette.claep.light.primary, const Color(0xFF4B6EE3));
    expect(TenantPalette.claep.dark.primary, const Color(0xFFB6C4FF));
    expect(TenantPalette.claep.light.onSurfaceSecondary, const Color(0xFF646363));
    expect(TenantPalette.claep.dark.surface, const Color(0xFF121318));
  });

  // Values of the Figma variable collection „M3“ (modes Light/Dark). Kept
  // out on purpose: primaryFixed (brand blue for banner and logo) and the dark
  // primary family, whose Figma white-on-#6484EC misses 4.5:1.
  test('claep folgt der Figma-Collection M3', () {
    const light = {
      'primaryContainer': 0xFFDEE3FF,
      'onPrimaryContainer': 0xFF163594,
      'secondary': 0xFF7C4E7E,
      'onSecondary': 0xFFFFFFFF,
      'secondaryContainer': 0xFFFAC8FF,
      'onSecondaryContainer': 0xFF6C0E75,
      'tertiaryContainer': 0xFFE3EF78,
      'onTertiaryContainer': 0xFF1C4D58,
      'onSurfaceVariant': 0xFF3F484A,
      'outline': 0xFF6F797A,
      'outlineVariant': 0xFFBFC8CA,
      'inversePrimary': 0xFFBEC8FF,
      'surfaceBright': 0xFFF7F7FF,
      'surfaceContainer': 0xFFF2F2FD,
      'surfaceContainerHigh': 0xFFE8E7EF,
      'surfaceContainerHighest': 0xFFE3E2E9,
    };
    const dark = {
      'secondary': 0xFFEDB4EB,
      'onSecondary': 0xFF49204D,
      'secondaryContainer': 0xFF861094,
      'onSecondaryContainer': 0xFFFAC8FF,
      'tertiaryContainer': 0xFF424B12,
      'onTertiaryContainer': 0xFFE3EF78,
      'onSurface': 0xFFE3E2E9,
      'onSurfaceVariant': 0xFFBFC8CA,
      'outline': 0xFF899294,
      'outlineVariant': 0xFF3F484A,
      'inverseSurface': 0xFFE3E2E9,
      'inversePrimary': 0xFF4B6EE3,
      'surfaceBright': 0xFF393942,
      'surfaceContainerLowest': 0xFF0D0D16,
      'surfaceContainer': 0xFF2D2D3C,
      'surfaceContainerHighest': 0xFF33343A,
    };
    for (final (colors, expected) in [
      (TenantPalette.claep.light, light),
      (TenantPalette.claep.dark, dark),
    ]) {
      final actual = _roles(colors);
      for (final MapEntry(:key, :value) in expected.entries) {
        expect(actual[key], Color(value), reason: key);
      }
    }
  });

  test('pinkus ist pink', () {
    expect(TenantPalette.pinkus.light.primary, const Color(0xFFBC004F));
    expect(TenantPalette.pinkus.dark.primary, const Color(0xFFFFB2BF));
  });
}
