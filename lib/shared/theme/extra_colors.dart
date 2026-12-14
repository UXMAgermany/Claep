import 'package:flutter/material.dart';

/// Palette colors Material's [ColorScheme] has no slot for.
@immutable
class ExtraColors extends ThemeExtension<ExtraColors> {
  const ExtraColors({
    required this.onSurfaceSecondary,
    required this.bannerLogoFg,
    required this.decorAccent,
  });

  final Color onSurfaceSecondary;

  /// See `PaletteColors.bannerLogoFg`.
  final Color bannerLogoFg;

  /// See `PaletteColors.decorAccent`.
  final Color decorAccent;

  @override
  ExtraColors copyWith({
    Color? onSurfaceSecondary,
    Color? bannerLogoFg,
    Color? decorAccent,
  }) =>
      ExtraColors(
        onSurfaceSecondary: onSurfaceSecondary ?? this.onSurfaceSecondary,
        bannerLogoFg: bannerLogoFg ?? this.bannerLogoFg,
        decorAccent: decorAccent ?? this.decorAccent,
      );

  @override
  ExtraColors lerp(ExtraColors? other, double t) {
    if (other == null) return this;
    return ExtraColors(
      onSurfaceSecondary:
          Color.lerp(onSurfaceSecondary, other.onSurfaceSecondary, t)!,
      bannerLogoFg: Color.lerp(bannerLogoFg, other.bannerLogoFg, t)!,
      decorAccent: Color.lerp(decorAccent, other.decorAccent, t)!,
    );
  }
}
