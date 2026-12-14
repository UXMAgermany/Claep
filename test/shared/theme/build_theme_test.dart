import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/shared/theme/extra_colors.dart';
import 'package:claep/shared/theme/pattern_colors.dart';
import 'package:claep/shared/theme/tenant_palette.dart';
import 'package:claep/shared/theme/theme.dart';

void main() {
  final light = buildTheme(TenantPalette.claep, Brightness.light);
  final dark = buildTheme(TenantPalette.claep, Brightness.dark);

  test('Farbschema kommt aus dem passenden Farbsatz', () {
    expect(light.colorScheme.brightness, Brightness.light);
    expect(light.colorScheme.primary, const Color(0xFF4B6EE3));
    expect(dark.colorScheme.brightness, Brightness.dark);
    expect(dark.colorScheme.primary, const Color(0xFFB6C4FF));
  });

  test('Outline-Buttons: Rand und Schrift in primary, ohne Fläche', () {
    for (final theme in [light, dark]) {
      final style = theme.outlinedButtonTheme.style!;
      final primary = theme.colorScheme.primary;
      expect(style.foregroundColor!.resolve({}), primary);
      expect(
        style.backgroundColor!.resolve({}),
        Colors.transparent,
        reason: 'wie Figma: nur Rand und Schrift, keine Fläche',
      );
      expect(style.side!.resolve({})!.color, primary);
      expect(
        style.side!.resolve({WidgetState.disabled})!.color,
        isNot(primary),
        reason: 'deaktiviert bleibt der Rand zurückgenommen',
      );
    }
  });

  test('Erweiterungen: Muster und onSurfaceSecondary', () {
    expect(light.extension<PatternColors>(), PatternColors.claepLight);
    expect(dark.extension<PatternColors>(), PatternColors.claepDark);
    expect(
      light.extension<ExtraColors>()!.onSurfaceSecondary,
      const Color(0xFF646363),
    );
    expect(
      dark.extension<ExtraColors>()!.onSurfaceSecondary,
      const Color(0xFFFAFAFA),
    );
  });

  test('claep-Eigenheiten des Dunkelmodus bleiben erhalten', () {
    // Light outlineVariant on purpose (as before the Figma M3 alignment).
    expect(dark.dividerTheme.color, const Color(0xFFBFC8CA));
    expect(dark.tabBarTheme.dividerColor, const Color(0xFFBFC8CA));
    expect(
      dark.textButtonTheme.style!.textStyle!.resolve({})!.color,
      const Color(0xFF4B6EE3),
    );
    expect(dark.sliderTheme.inactiveTrackColor, const Color(0xFF121318));
    expect(dark.chipTheme.backgroundColor, Colors.transparent);
    expect(
      dark.filledButtonTheme.style!.minimumSize!.resolve({}),
      const Size(50, 40),
    );
  });

  test('claep-Eigenheiten des Hellmodus bleiben erhalten', () {
    final border =
        light.inputDecorationTheme.border! as OutlineInputBorder;
    // Dark outline on purpose (as before the Figma M3 alignment).
    expect(border.borderSide.color, const Color(0xFF899294));
    expect(
      light.filledButtonTheme.style!.minimumSize!.resolve({}),
      const Size(20, 40),
    );
    expect(light.sliderTheme.inactiveTrackColor, isNull);
  });

  test('Schalter nutzen primary bzw. surfaceBright', () {
    expect(
      light.switchTheme.trackColor!.resolve({WidgetState.selected}),
      const Color(0xFF4B6EE3),
    );
    expect(light.switchTheme.trackColor!.resolve({}), const Color(0xFFF7F7FF));
  });

  test('pinkus färbt dieselben Stellen pink', () {
    final pink = buildTheme(TenantPalette.pinkus, Brightness.light);
    expect(pink.colorScheme.primary, const Color(0xFFBC004F));
    expect(
      pink.switchTheme.trackColor!.resolve({WidgetState.selected}),
      const Color(0xFFBC004F),
    );
    expect(pink.extension<PatternColors>(), PatternColors.pinkusLight);
  });

  test('Banner-Logo bleibt in jedem Theme CLÄP-Blau', () {
    const claepBlue = Color(0xFF4B6EE3);
    for (final palette in [TenantPalette.claep, TenantPalette.pinkus]) {
      for (final brightness in Brightness.values) {
        expect(
          buildTheme(palette, brightness)
              .extension<ExtraColors>()!
              .bannerLogoFg,
          claepBlue,
        );
      }
    }
  });
}
