import 'package:flutter/material.dart';

/// One color set (light or dark) of a tenant palette.
@immutable
class PaletteColors {
  const PaletteColors({
    required this.primary,
    required this.primaryFixed,
    required this.primaryContainer,
    required this.onPrimary,
    required this.onPrimaryContainer,
    required this.inversePrimary,
    required this.secondary,
    required this.onSecondary,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.surface,
    required this.surfaceDim,
    required this.surfaceBright,
    required this.surfaceContainer,
    required this.surfaceContainerLow,
    required this.surfaceContainerLowest,
    required this.surfaceContainerHigh,
    required this.surfaceContainerHighest,
    required this.inverseSurface,
    required this.error,
    required this.onError,
    required this.errorContainer,
    required this.onErrorContainer,
    required this.onSurface,
    required this.onSurfaceSecondary,
    required this.onSurfaceVariant,
    required this.outline,
    required this.outlineVariant,
    required this.tertiaryContainer,
    required this.onTertiaryContainer,
    required this.decorAccent,
    this.bannerLogoFg = claepBlue,
  });

  /// CLÄP brand blue. The logo keeps it in every tenant theme.
  static const Color claepBlue = Color(0xFF4B6EE3);

  final Color primary;
  final Color primaryFixed;
  final Color primaryContainer;
  final Color onPrimary;
  final Color onPrimaryContainer;
  final Color inversePrimary;
  final Color secondary;
  final Color onSecondary;
  final Color secondaryContainer;
  final Color onSecondaryContainer;
  final Color surface;
  final Color surfaceDim;
  final Color surfaceBright;
  final Color surfaceContainer;
  final Color surfaceContainerLow;
  final Color surfaceContainerLowest;
  final Color surfaceContainerHigh;
  final Color surfaceContainerHighest;
  final Color inverseSurface;
  final Color error;
  final Color onError;
  final Color errorContainer;
  final Color onErrorContainer;
  final Color onSurface;
  final Color onSurfaceSecondary;
  final Color onSurfaceVariant;
  final Color outline;
  final Color outlineVariant;
  final Color tertiaryContainer;
  final Color onTertiaryContainer;

  /// Stronger accent of the decorative shapes, e.g. the ring on the logged-out
  /// profile page. Figma tone primary70; dark mirrors it 20 tones above
  /// [primaryContainer].
  final Color decorAccent;

  /// CLÄP logo in the app bar banner and the profile tab. Defaults to
  /// [claepBlue]; a theme sets it only as an exception.
  final Color bannerLogoFg;
}
