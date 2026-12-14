import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/shared/theme/theme.dart';

void main() {
  test('Headlines sind Work Sans (Figma Basis)', () {
    for (final style in [
      textTheme.headlineLarge!,
      textTheme.headlineMedium!,
      textTheme.headlineSmall!,
    ]) {
      expect(style.fontFamily, 'WorkSans');
      expect(style.fontWeight, FontWeight.w400);
    }
    expect(textTheme.headlineLarge!.fontSize, 32);
    expect(textTheme.headlineMedium!.fontSize, 28);
    expect(textTheme.headlineSmall!.fontSize, 24);
  });

  test('Headline Emphasized ist Boldonse 400 in kleinerer Größe', () {
    final e = emphasizedTextTheme;
    expect(
      [e.headlineLarge!, e.headlineMedium!, e.headlineSmall!]
          .map((s) => (s.fontFamily, s.fontWeight, s.fontSize)),
      [
        ('Boldonse', FontWeight.w400, 24),
        ('Boldonse', FontWeight.w400, 20),
        ('Boldonse', FontWeight.w400, 18),
      ],
    );
  });

  test('Emphasized hebt Title/Label auf 600 und Body auf 500, sonst gleich',
      () {
    final pairs = {
      'titleLarge': (textTheme.titleLarge!, emphasizedTextTheme.titleLarge!),
      'titleMedium': (textTheme.titleMedium!, emphasizedTextTheme.titleMedium!),
      'titleSmall': (textTheme.titleSmall!, emphasizedTextTheme.titleSmall!),
      'labelLarge': (textTheme.labelLarge!, emphasizedTextTheme.labelLarge!),
      'labelMedium': (textTheme.labelMedium!, emphasizedTextTheme.labelMedium!),
      'labelSmall': (textTheme.labelSmall!, emphasizedTextTheme.labelSmall!),
      'bodyLarge': (textTheme.bodyLarge!, emphasizedTextTheme.bodyLarge!),
      'bodyMedium': (textTheme.bodyMedium!, emphasizedTextTheme.bodyMedium!),
      'bodySmall': (textTheme.bodySmall!, emphasizedTextTheme.bodySmall!),
    };
    pairs.forEach((name, pair) {
      final (base, emph) = pair;
      final weight =
          name.startsWith('body') ? FontWeight.w500 : FontWeight.w600;
      expect(emph.fontWeight, weight, reason: name);
      expect(emph, base.copyWith(fontWeight: weight), reason: name);
    });
  });

  test('Boldonse kommt nur in Regular (400) vor', () {
    for (final theme in [textTheme, emphasizedTextTheme]) {
      for (final style in [
        theme.displayLarge,
        theme.displayMedium,
        theme.displaySmall,
        theme.headlineLarge,
        theme.headlineMedium,
        theme.headlineSmall,
      ]) {
        if (style!.fontFamily == 'Boldonse') {
          expect(style.fontWeight, FontWeight.w400);
        }
      }
    }
  });
}
