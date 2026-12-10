import 'package:flutter/material.dart';
import 'package:claep/shared/theme/extra_colors.dart';
import 'package:claep/shared/theme/palette_colors.dart';
import 'package:claep/shared/theme/tenant_palette.dart';

class ThemeTextStyles {
  static const TextStyle bodyMedium = TextStyle(
    fontFamily: "WorkSans",
    fontSize: 16,
  );

  static const TextStyle labelLarge = TextStyle(
    fontFamily: "WorkSans",
    fontSize: 14,
    fontWeight: FontWeight.w500,
  );
}

/// Text styles from the Figma typescale ("Baseline"). Headlines are Work
/// Sans; Boldonse is only used by display and the emphasized headlines.
/// Letter spacing keeps the app values (Figma tracking variables).
const TextTheme textTheme = TextTheme(
  headlineLarge: TextStyle(
    fontFamily: "WorkSans",
    fontWeight: FontWeight.w400,
    fontSize: 32.0,
    height: 40 / 32,
  ),
  headlineMedium: TextStyle(
    fontFamily: "WorkSans",
    fontWeight: FontWeight.w400,
    fontSize: 28.0,
    height: 36 / 28,
  ),
  headlineSmall: TextStyle(
    fontFamily: "WorkSans",
    fontWeight: FontWeight.w400,
    fontSize: 24.0,
    height: 32 / 24,
  ),
  titleLarge: TextStyle(
    fontFamily: "WorkSans",
    fontWeight: FontWeight.w400,
    fontSize: 22.0,
    height: 1.27,
  ),
  titleMedium: TextStyle(
    fontFamily: "WorkSans",
    fontWeight: FontWeight.w500,
    fontSize: 16.0,
    height: 1.5,
    letterSpacing: 0.15,
  ),
  titleSmall: TextStyle(
    fontFamily: "WorkSans",
    fontWeight: FontWeight.w500,
    fontSize: 14.0,
    height: 1.42,
    letterSpacing: 0.1,
  ),
  bodyLarge: TextStyle(
    fontFamily: "WorkSans",
    fontWeight: FontWeight.w400,
    fontSize: 16.0,
    height: 1.5,
    letterSpacing: 0.25,
  ),
  bodyMedium: TextStyle(
    fontFamily: "WorkSans",
    fontWeight: FontWeight.w400,
    fontSize: 14.0,
    height: 1.42,
    letterSpacing: 0.2,
  ),
  bodySmall: TextStyle(
    fontFamily: "WorkSans",
    fontWeight: FontWeight.w400,
    fontSize: 12.0,
    height: 1.33,
    letterSpacing: 0.2,
  ),
  labelLarge: TextStyle(
    fontFamily: "WorkSans",
    fontWeight: FontWeight.w500,
    fontSize: 14.0,
    height: 1.42,
    letterSpacing: 0.1,
  ),
  labelMedium: TextStyle(
    fontFamily: "WorkSans",
    fontWeight: FontWeight.w500,
    fontSize: 12.0,
    height: 1.33,
    letterSpacing: 0.1,
  ),
  labelSmall: TextStyle(
    fontFamily: "WorkSans",
    fontWeight: FontWeight.w500,
    fontSize: 11.0,
    height: 1.45,
    letterSpacing: 0.5,
  ),
  displayLarge: TextStyle(
    fontFamily: "Boldonse",
    fontWeight: FontWeight.w400,
    fontSize: 50.0,
    height: 80 / 50,
    letterSpacing: -0.25,
  ),
  displayMedium: TextStyle(
    fontFamily: "Boldonse",
    fontWeight: FontWeight.w400,
    fontSize: 40.0,
    height: 64 / 40,
  ),
  displaySmall: TextStyle(
    fontFamily: "Boldonse",
    fontWeight: FontWeight.w400,
    fontSize: 36.0,
    height: 56 / 36,
  ),
);

/// Emphasized variants of [textTheme] ("Emphasis" in Figma). Headlines
/// switch to Boldonse in a smaller size, since Boldonse runs larger than
/// Work Sans. Title and label use 600, body 500. Boldonse has only 400.
const TextTheme emphasizedTextTheme = TextTheme(
  headlineLarge: TextStyle(
    fontFamily: "Boldonse",
    fontWeight: FontWeight.w400,
    fontSize: 24.0,
    height: 40 / 24,
  ),
  headlineMedium: TextStyle(
    fontFamily: "Boldonse",
    fontWeight: FontWeight.w400,
    fontSize: 20.0,
    height: 36 / 20,
  ),
  headlineSmall: TextStyle(
    fontFamily: "Boldonse",
    fontWeight: FontWeight.w400,
    fontSize: 18.0,
    height: 32 / 18,
  ),
  titleLarge: TextStyle(
    fontFamily: "WorkSans",
    fontWeight: FontWeight.w600,
    fontSize: 22.0,
    height: 1.27,
  ),
  titleMedium: TextStyle(
    fontFamily: "WorkSans",
    fontWeight: FontWeight.w600,
    fontSize: 16.0,
    height: 1.5,
    letterSpacing: 0.15,
  ),
  titleSmall: TextStyle(
    fontFamily: "WorkSans",
    fontWeight: FontWeight.w600,
    fontSize: 14.0,
    height: 1.42,
    letterSpacing: 0.1,
  ),
  bodyLarge: TextStyle(
    fontFamily: "WorkSans",
    fontWeight: FontWeight.w500,
    fontSize: 16.0,
    height: 1.5,
    letterSpacing: 0.25,
  ),
  bodyMedium: TextStyle(
    fontFamily: "WorkSans",
    fontWeight: FontWeight.w500,
    fontSize: 14.0,
    height: 1.42,
    letterSpacing: 0.2,
  ),
  bodySmall: TextStyle(
    fontFamily: "WorkSans",
    fontWeight: FontWeight.w500,
    fontSize: 12.0,
    height: 1.33,
    letterSpacing: 0.2,
  ),
  labelLarge: TextStyle(
    fontFamily: "WorkSans",
    fontWeight: FontWeight.w600,
    fontSize: 14.0,
    height: 1.42,
    letterSpacing: 0.1,
  ),
  labelMedium: TextStyle(
    fontFamily: "WorkSans",
    fontWeight: FontWeight.w600,
    fontSize: 12.0,
    height: 1.33,
    letterSpacing: 0.1,
  ),
  labelSmall: TextStyle(
    fontFamily: "WorkSans",
    fontWeight: FontWeight.w600,
    fontSize: 11.0,
    height: 1.45,
    letterSpacing: 0.5,
  ),
  displayLarge: TextStyle(
    fontFamily: "Boldonse",
    fontWeight: FontWeight.w400,
    fontSize: 50.0,
    height: 80 / 50,
    letterSpacing: -0.25,
  ),
  displayMedium: TextStyle(
    fontFamily: "Boldonse",
    fontWeight: FontWeight.w400,
    fontSize: 40.0,
    height: 64 / 40,
  ),
  displaySmall: TextStyle(
    fontFamily: "Boldonse",
    fontWeight: FontWeight.w400,
    fontSize: 36.0,
    height: 56 / 36,
  ),
);

/// Material theme of a tenant [palette] for one [brightness]. Fonts and
/// component styles are the same for every tenant; only colors change.
/// Outlined buttons are drawn in `primary` without a fill (Figma); disabled
/// ones keep the Material 3 muted outline.
WidgetStateProperty<BorderSide> _outlinedButtonSide(PaletteColors c) =>
    WidgetStateProperty.resolveWith(
      (states) => BorderSide(
        color: states.contains(WidgetState.disabled)
            ? c.onSurface.withValues(alpha: 0.12)
            : c.primary,
      ),
    );

ThemeData buildTheme(TenantPalette palette, Brightness brightness) =>
    brightness == Brightness.dark ? _buildDark(palette) : _buildLight(palette);

ThemeData _buildLight(TenantPalette palette) {
  final c = palette.light;
  final dark = palette.dark;
  return ThemeData(
    scaffoldBackgroundColor: Colors.transparent,
    extensions: [
      palette.patternsLight,
      ExtraColors(
        onSurfaceSecondary: c.onSurfaceSecondary,
        bannerLogoFg: c.bannerLogoFg,
        decorAccent: c.decorAccent,
      ),
    ],
    useMaterial3: true,
    textTheme: textTheme,
    colorScheme: ColorScheme(
      primary: c.primary,
      primaryFixed: c.primaryFixed,
      primaryContainer: c.primaryContainer,
      inversePrimary: c.inversePrimary,
      secondary: c.secondary,
      secondaryContainer: c.secondaryContainer,
      onSecondaryContainer: c.onSecondaryContainer,
      surface: c.surface,
      surfaceDim: c.surfaceDim,
      surfaceBright: c.surfaceBright,
      surfaceContainer: c.surfaceContainer,
      surfaceContainerLow: c.surfaceContainerLow,
      surfaceContainerLowest: c.surfaceContainerLowest,
      surfaceContainerHigh: c.surfaceContainerHigh,
      surfaceContainerHighest: c.surfaceContainerHighest,
      inverseSurface: c.inverseSurface,
      error: c.error,
      errorContainer: c.errorContainer,
      onPrimary: c.onPrimary,
      onPrimaryContainer: c.onPrimaryContainer,
      onSecondary: c.onSecondary,
      onSurface: c.onSurface,
      onSurfaceVariant: c.onSurfaceVariant,
      onError: c.onError,
      onErrorContainer: c.onErrorContainer,
      tertiaryContainer: c.tertiaryContainer,
      onTertiaryContainer: c.onTertiaryContainer,
      brightness: Brightness.light,
      outline: c.outline,
      outlineVariant: c.outlineVariant,
    ),
    appBarTheme: AppBarTheme(
      surfaceTintColor: c.onSurface,
      backgroundColor: Colors.transparent,
    ),
    dividerTheme: DividerThemeData(color: c.outlineVariant),
    navigationBarTheme: NavigationBarThemeData(
      indicatorColor: c.secondaryContainer,
      overlayColor: WidgetStateProperty.all(Colors.transparent),
      iconTheme: WidgetStateProperty.resolveWith<IconThemeData>((states) {
        if (states.contains(WidgetState.selected)) {
          return IconThemeData(
            color: c.onSecondaryContainer,
          ); // selected icon color
        }
        return IconThemeData(
          color: c.onSurfaceVariant,
        ); // unselected icon color
      }),
      labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((states) {
        if (states.contains(WidgetState.selected)) {
          return TextStyle(
            color: c.onSecondaryContainer,
          ); // selected text color
        }
        return TextStyle(
          color: c.onSurfaceVariant,
        ); // unselected text color
      }),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      surfaceTintColor: Colors.transparent,
      backgroundColor: c.surface,
    ),
    dropdownMenuTheme: DropdownMenuThemeData(
      inputDecorationTheme: InputDecorationTheme(
        constraints: BoxConstraints.tight(const Size.fromHeight(40)),
        contentPadding: const EdgeInsets.only(left: 16, bottom: 16),
        border: OutlineInputBorder(
          borderSide: BorderSide(color: c.outline),
          borderRadius: BorderRadius.circular(24),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: c.outline),
          borderRadius: BorderRadius.circular(24),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: c.outline),
          borderRadius: BorderRadius.circular(24),
        ),
        filled: true,
        fillColor: c.surfaceDim,
      ),
    ),
    dialogTheme: DialogThemeData(backgroundColor: c.surfaceDim),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: c.primary,
        foregroundColor: c.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
      ),
    ),
    switchTheme: SwitchThemeData(
      trackColor: WidgetStateProperty.resolveWith<Color>((states) {
        if (states.contains(WidgetState.selected)) {
          return c.primary;
        }
        return c.surfaceBright;
      }),
      thumbIcon: WidgetStateProperty.resolveWith<Icon?>((
        Set<WidgetState> states,
      ) {
        if (states.contains(WidgetState.selected)) {
          return Icon(Icons.check, color: c.primary);
        } else {
          return Icon(Icons.close, color: c.surfaceBright);
        }
      }),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        side: WidgetStateProperty.all<BorderSide>(
          BorderSide(color: c.surfaceContainerHighest),
        ),
        backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.selected)) {
            return c.surfaceContainerHigh;
          }
          return c.surfaceBright;
        }),
        foregroundColor: WidgetStateProperty.all<Color>(
          c.onSurface,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(20, 40),
        textStyle: ThemeTextStyles.labelLarge.copyWith(
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        foregroundColor: c.primary,
        backgroundColor: Colors.transparent,
      ).copyWith(side: _outlinedButtonSide(c)),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        textStyle: ThemeTextStyles.labelLarge.copyWith(
          color: c.primary,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      ),
    ),
    tabBarTheme: TabBarThemeData(
      dividerColor: c.outlineVariant,
      labelColor: c.primary,
      unselectedLabelColor: c.onSurfaceVariant,
    ),
    inputDecorationTheme: InputDecorationThemeData(
      errorMaxLines: 3,
      border: OutlineInputBorder(
        borderSide: BorderSide(color: dark.outline, width: 1),
        borderRadius: BorderRadius.circular(4),
      ),
    ),
  );
}

ThemeData _buildDark(TenantPalette palette) {
  final c = palette.dark;
  final light = palette.light;
  return ThemeData(
    scaffoldBackgroundColor: Colors.transparent,
    extensions: [
      palette.patternsDark,
      ExtraColors(
        onSurfaceSecondary: c.onSurfaceSecondary,
        bannerLogoFg: c.bannerLogoFg,
        decorAccent: c.decorAccent,
      ),
    ],
    textTheme: textTheme,
    colorScheme: ColorScheme(
      brightness: Brightness.dark,
      primary: c.primary,
      primaryFixed: c.primaryFixed,
      primaryContainer: c.primaryContainer,
      inversePrimary: c.inversePrimary,
      secondary: c.secondary,
      secondaryContainer: c.secondaryContainer,
      onSecondaryContainer: c.onSecondaryContainer,
      surface: c.surface,
      surfaceDim: c.surfaceDim,
      surfaceBright: c.surfaceBright,
      surfaceContainer: c.surfaceContainer,
      surfaceContainerLow: c.surfaceContainerLow,
      surfaceContainerLowest: c.surfaceContainerLowest,
      surfaceContainerHigh: c.surfaceContainerHigh,
      surfaceContainerHighest: c.surfaceContainerHighest,
      inverseSurface: c.inverseSurface,
      error: c.error,
      errorContainer: c.errorContainer,
      onPrimary: c.onPrimary,
      onPrimaryContainer: c.onPrimaryContainer,
      onSecondary: c.onSecondary,
      onSurface: c.onSurface,
      onSurfaceVariant: c.onSurfaceVariant,
      onError: c.onError,
      onErrorContainer: c.onErrorContainer,
      tertiaryContainer: c.tertiaryContainer,
      onTertiaryContainer: c.onTertiaryContainer,
      outline: c.outline,
      outlineVariant: c.outlineVariant,
    ),
    useMaterial3: true,
    navigationBarTheme: NavigationBarThemeData(
      indicatorColor: c.secondaryContainer,
      overlayColor: WidgetStateProperty.all(Colors.transparent),
      iconTheme: WidgetStateProperty.resolveWith<IconThemeData>((states) {
        if (states.contains(WidgetState.selected)) {
          return IconThemeData(
            color: c.onSecondaryContainer,
          ); // selected icon color
        }
        return IconThemeData(
          color: c.onSurfaceVariant,
        ); // unselected icon color
      }),
      labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((states) {
        if (states.contains(WidgetState.selected)) {
          return TextStyle(
            color: c.onSecondaryContainer,
            // fontWeight: FontWeight.w500,
          ); // selected text color
        }
        return TextStyle(
          color: c.onSurfaceVariant,
          // fontWeight: FontWeight.w500,
        ); // unselected text color
      }),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      surfaceTintColor: Colors.transparent,
      backgroundColor: c.surface,
    ),
    dropdownMenuTheme: DropdownMenuThemeData(
      inputDecorationTheme: InputDecorationTheme(
        constraints: BoxConstraints.tight(const Size.fromHeight(40)),
        contentPadding: const EdgeInsets.only(left: 16, bottom: 16),
        border: OutlineInputBorder(
          borderSide: BorderSide(color: c.outline),
          borderRadius: BorderRadius.circular(24),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: c.outline),
          borderRadius: BorderRadius.circular(24),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: c.outline),
          borderRadius: BorderRadius.circular(24),
        ),
        filled: true,
        fillColor: c.surfaceDim,
      ),
    ),
    dialogTheme: DialogThemeData(backgroundColor: c.surfaceDim),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: c.primary,
        foregroundColor: c.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
      ),
    ),
    switchTheme: SwitchThemeData(
      trackColor: WidgetStateProperty.resolveWith<Color>((states) {
        if (states.contains(WidgetState.selected)) {
          return c.primary;
        }
        return c.surfaceBright;
      }),
      thumbIcon: WidgetStateProperty.resolveWith<Icon?>((
        Set<WidgetState> states,
      ) {
        if (states.contains(WidgetState.selected)) {
          return Icon(Icons.check, color: c.primary);
        } else {
          return Icon(Icons.close, color: c.surfaceBright);
        }
      }),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        side: WidgetStateProperty.all<BorderSide>(
          BorderSide(color: c.surfaceContainerHighest),
        ),
        backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.selected)) {
            return c.surfaceContainerHigh;
          }
          return c.surfaceBright;
        }),
        foregroundColor: WidgetStateProperty.all<Color>(
          c.onSurface,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(50, 40),
        textStyle: ThemeTextStyles.labelLarge,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    dividerTheme: DividerThemeData(color: light.outlineVariant),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        foregroundColor: c.primary,
        backgroundColor: Colors.transparent,
      ).copyWith(side: _outlinedButtonSide(c)),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        textStyle: ThemeTextStyles.labelLarge.copyWith(
          color: light.primary,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      ),
    ),
    tabBarTheme: TabBarThemeData(
      dividerColor: light.outlineVariant,
      labelColor: c.primary,
      unselectedLabelColor: c.onSurface,
    ),
    appBarTheme: AppBarTheme(
      surfaceTintColor: c.onSurface,
      backgroundColor: Colors.transparent,
    ),
    sliderTheme: SliderThemeData(
      inactiveTrackColor: c.surface,
    ),
    chipTheme: ChipThemeData(backgroundColor: Colors.transparent),
    inputDecorationTheme: InputDecorationThemeData(
      errorMaxLines: 3,
      border: OutlineInputBorder(
        borderSide: BorderSide(color: c.outline, width: 1),
        borderRadius: BorderRadius.circular(4),
      ),
    ),
  );
}
