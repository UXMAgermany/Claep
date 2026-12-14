import 'package:flutter/material.dart';
import 'package:claep/shared/models/background_pattern.dart';

typedef PatternPalette = ({Color ground, Color shapes, String label});

/// Colors and screen-reader names of the background pattern per
/// [PatternVariant], resolved per brightness through the theme.
@immutable
class PatternColors extends ThemeExtension<PatternColors> {
  const PatternColors({
    required this.primary,
    required this.secondary,
    required this.tertiary,
    required this.extended,
    required this.neutral,
  });

  final PatternPalette primary, secondary, tertiary, extended, neutral;

  /// claep values from the design. `neutral` keeps the JUP grey, which the
  /// design did not change. [PatternPalette.label] names the color for screen
  /// readers and must follow a color change.
  static const claepLight = PatternColors(
    primary: (
      ground: Color(0xFFCFDBF9),
      shapes: Color(0xFFB9C9F9),
      label: 'Blau',
    ),
    secondary: (
      ground: Color(0xFFFAE3FC),
      shapes: Color(0xFFF7D4FF),
      label: 'Rosa',
    ),
    tertiary: (
      ground: Color(0xFFF4F4AB),
      shapes: Color(0xFFE5EB81),
      label: 'Lime',
    ),
    extended: (
      ground: Color(0xFFB1D8DD),
      shapes: Color(0xFF8BC9D1),
      label: 'Petrol',
    ),
    neutral: (
      ground: Color(0xFFF5EFEF),
      shapes: Color(0xFFE7E3E4),
      label: 'Grau',
    ),
  );

  static const claepDark = PatternColors(
    primary: (
      ground: Color(0xFF00174A),
      shapes: Color(0xFF002A77),
      label: 'Blau',
    ),
    secondary: (
      ground: Color(0xFF56065E),
      shapes: Color(0xFF6E1A7A),
      label: 'Rosa',
    ),
    tertiary: (
      ground: Color(0xFF494903),
      shapes: Color(0xFF54520A),
      label: 'Lime',
    ),
    extended: (
      ground: Color(0xFF114249),
      shapes: Color(0xFF1A5661),
      label: 'Petrol',
    ),
    neutral: (
      ground: Color(0xFF1B1B1B),
      shapes: Color(0xFF303030),
      label: 'Grau',
    ),
  );

  /// Test theme in pink tones.
  static const pinkusLight = PatternColors(
    primary: (
      ground: Color(0xFFFFD9DE),
      shapes: Color(0xFFFFB2BF),
      label: 'Pink',
    ),
    secondary: (
      ground: Color(0xFFFFDBCD),
      shapes: Color(0xFFFFB693),
      label: 'Apricot',
    ),
    tertiary: (
      ground: Color(0xFFEBDDFF),
      shapes: Color(0xFFD5BBFF),
      label: 'Flieder',
    ),
    extended: (
      ground: Color(0xFFFFDAD6),
      shapes: Color(0xFFFFB4AB),
      label: 'Koralle',
    ),
    neutral: (
      ground: Color(0xFFF5EFEF),
      shapes: Color(0xFFE7E3E4),
      label: 'Grau',
    ),
  );

  static const pinkusDark = pinkusLight;
  PatternPalette byVariant(PatternVariant variant) => switch (variant) {
    PatternVariant.primary => primary,
    PatternVariant.secondary => secondary,
    PatternVariant.tertiary => tertiary,
    PatternVariant.extended => extended,
    PatternVariant.neutral => neutral,
  };

  @override
  PatternColors copyWith({
    PatternPalette? primary,
    PatternPalette? secondary,
    PatternPalette? tertiary,
    PatternPalette? extended,
    PatternPalette? neutral,
  }) {
    return PatternColors(
      primary: primary ?? this.primary,
      secondary: secondary ?? this.secondary,
      tertiary: tertiary ?? this.tertiary,
      extended: extended ?? this.extended,
      neutral: neutral ?? this.neutral,
    );
  }

  /// Snaps to [this] or [other] at t = 0.5 instead of blending colors.
  ///
  /// Every blended palette would be a new color-mapper cache key in
  /// `PatternBackground`, so flutter_svg would re-parse the full-screen SVG on
  /// each frame of a theme transition.
  @override
  PatternColors lerp(PatternColors? other, double t) {
    if (other == null) return this;
    return t < 0.5 ? this : other;
  }
}
