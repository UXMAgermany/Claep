import 'package:flutter/material.dart';
import 'package:claep/shared/theme/palette_colors.dart';
import 'package:claep/shared/theme/pattern_colors.dart';

/// All colors of one tenant theme: a light and a dark set plus the
/// background pattern colors. Fonts and component styles are shared.
@immutable
class TenantPalette {
  const TenantPalette({
    required this.light,
    required this.dark,
    required this.patternsLight,
    required this.patternsDark,
  });

  final PaletteColors light;
  final PaletteColors dark;
  final PatternColors patternsLight;
  final PatternColors patternsDark;

  static const claep = TenantPalette(
    light: _claepLight,
    dark: _claepDark,
    patternsLight: PatternColors.claepLight,
    patternsDark: PatternColors.claepDark,
  );

  /// Test theme, generated once from a pink Material seed (vibrant).
  static const pinkus = TenantPalette(
    light: _pinkusLight,
    dark: _pinkusDark,
    patternsLight: PatternColors.pinkusLight,
    patternsDark: PatternColors.pinkusDark,
  );
}

// CLÄP colours follow the Figma variable collection „M3“ (modes Light and
// Dark), except primaryFixed (brand blue for banner and logo, not the M3 tone)
// and the dark primary family: Figma's white on #6484EC misses 4.5:1.
const _claepLight = PaletteColors(
  primary: Color(0xFF4B6EE3),
  primaryFixed: Color(0xFF4B6EE3),
  primaryContainer: Color(0xFFDEE3FF),
  onPrimary: Color(0xFFFFFFFF),
  onPrimaryContainer: Color(0xFF163594),
  inversePrimary: Color(0xFFBEC8FF),
  secondary: Color(0xFF7C4E7E),
  onSecondary: Color(0xFFFFFFFF),
  secondaryContainer: Color(0xFFFAC8FF),
  onSecondaryContainer: Color(0xFF6C0E75),
  surface: Color(0xFFFAF8FF),
  surfaceDim: Color(0xFFDAD9E0),
  surfaceBright: Color(0xFFF7F7FF),
  surfaceContainer: Color(0xFFF2F2FD),
  surfaceContainerLow: Color(0xFFF4F3FA),
  surfaceContainerLowest: Color(0xFFFFFFFF),
  surfaceContainerHigh: Color(0xFFE8E7EF),
  surfaceContainerHighest: Color(0xFFE3E2E9),
  inverseSurface: Color(0xFF2F3036),
  error: Color(0xFFBA1A1A),
  onError: Color(0xFFFFFFFF),
  errorContainer: Color(0xFFFFDAD6),
  onErrorContainer: Color(0xFF93000A),
  onSurface: Color(0xFF1A1B21),
  onSurfaceSecondary: Color(0xFF646363),
  onSurfaceVariant: Color(0xFF3F484A),
  outline: Color(0xFF6F797A),
  outlineVariant: Color(0xFFBFC8CA),
  tertiaryContainer: Color(0xFFE3EF78),
  onTertiaryContainer: Color(0xFF1C4D58),
  decorAccent: Color(0xFF91A7FF),
);

const _claepDark = PaletteColors(
  primary: Color(0xFFB6C4FF),
  primaryFixed: Color(0xFF4B6EE3),
  primaryContainer: Color(0xFF354479),
  onPrimary: Color(0xFF1E2D61),
  onPrimaryContainer: Color(0xFFDCE1FF),
  inversePrimary: Color(0xFF4B6EE3),
  secondary: Color(0xFFEDB4EB),
  onSecondary: Color(0xFF49204D),
  secondaryContainer: Color(0xFF861094),
  onSecondaryContainer: Color(0xFFFAC8FF),
  surface: Color(0xFF121318),
  surfaceDim: Color(0xFF121318),
  surfaceBright: Color(0xFF393942),
  surfaceContainer: Color(0xFF2D2D3C),
  surfaceContainerLow: Color(0xFF1A1B21),
  surfaceContainerLowest: Color(0xFF0D0D16),
  surfaceContainerHigh: Color(0xFF292A2F),
  surfaceContainerHighest: Color(0xFF33343A),
  inverseSurface: Color(0xFFE3E2E9),
  error: Color(0xFFFFB4AB),
  onError: Color(0xFF690005),
  errorContainer: Color(0xFF93000A),
  onErrorContainer: Color(0xFFFFDAD6),
  onSurface: Color(0xFFE3E2E9),
  onSurfaceSecondary: Color(0xFFFAFAFA),
  onSurfaceVariant: Color(0xFFBFC8CA),
  outline: Color(0xFF899294),
  outlineVariant: Color(0xFF3F484A),
  tertiaryContainer: Color(0xFF424B12),
  onTertiaryContainer: Color(0xFFE3EF78),
  decorAccent: Color(0xFF6674AD),
);

const _pinkusLight = PaletteColors(
  primary: Color(0xFFBC004F),
  primaryFixed: Color(0xFFBC004F),
  primaryContainer: Color(0xFFFFD9DE),
  onPrimary: Color(0xFFFFFFFF),
  onPrimaryContainer: Color(0xFF90003B),
  inversePrimary: Color(0xFFFFB2BF),
  secondary: Color(0xFF82524C),
  onSecondary: Color(0xFFFFFFFF),
  secondaryContainer: Color(0xFFFFDAD6),
  onSecondaryContainer: Color(0xFF673B36),
  surface: Color(0xFFFFF8F7),
  surfaceDim: Color(0xFFEED4D7),
  surfaceBright: Color(0xFFFFF8F7),
  surfaceContainer: Color(0xFFFFE9EB),
  surfaceContainerLow: Color(0xFFFFF0F1),
  surfaceContainerLowest: Color(0xFFFFFFFF),
  surfaceContainerHigh: Color(0xFFFDE2E5),
  surfaceContainerHighest: Color(0xFFF7DCDF),
  inverseSurface: Color(0xFF3C2C2F),
  error: Color(0xFFBA1A1A),
  onError: Color(0xFFFFFFFF),
  errorContainer: Color(0xFFFFDAD6),
  onErrorContainer: Color(0xFF93000A),
  onSurface: Color(0xFF26181A),
  onSurfaceSecondary: Color(0xFF646363),
  onSurfaceVariant: Color(0xFF574145),
  outline: Color(0xFF8A7174),
  outlineVariant: Color(0xFFDDBFC3),
  tertiaryContainer: Color(0xFFFFDBCD),
  onTertiaryContainer: Color(0xFF6D3820),
  // Like CLÄP until the design defines Pinkus shapes.
  decorAccent: Color(0xFF91A7FF),
);

const _pinkusDark = PaletteColors(
  primary: Color(0xFFFFB2BF),
  primaryFixed: Color(0xFFBC004F),
  primaryContainer: Color(0xFF90003B),
  onPrimary: Color(0xFF660028),
  onPrimaryContainer: Color(0xFFFFD9DE),
  inversePrimary: Color(0xFFBC004F),
  secondary: Color(0xFFF5B7B0),
  onSecondary: Color(0xFF4C2521),
  secondaryContainer: Color(0xFF673B36),
  onSecondaryContainer: Color(0xFFFFDAD6),
  surface: Color(0xFF1D1012),
  surfaceDim: Color(0xFF1D1012),
  surfaceBright: Color(0xFF463537),
  surfaceContainer: Color(0xFF2A1C1E),
  surfaceContainerLow: Color(0xFF26181A),
  surfaceContainerLowest: Color(0xFF170B0D),
  surfaceContainerHigh: Color(0xFF362628),
  surfaceContainerHighest: Color(0xFF413033),
  inverseSurface: Color(0xFFF7DCDF),
  error: Color(0xFFFFB4AB),
  onError: Color(0xFF690005),
  errorContainer: Color(0xFF93000A),
  onErrorContainer: Color(0xFFFFDAD6),
  onSurface: Color(0xFFF7DCDF),
  onSurfaceSecondary: Color(0xFFFAFAFA),
  onSurfaceVariant: Color(0xFFDDBFC3),
  outline: Color(0xFFA58A8E),
  outlineVariant: Color(0xFF574145),
  tertiaryContainer: Color(0xFF6D3820),
  onTertiaryContainer: Color(0xFFFFDBCD),
  // Like CLÄP until the design defines Pinkus shapes.
  decorAccent: Color(0xFF6674AD),
);
