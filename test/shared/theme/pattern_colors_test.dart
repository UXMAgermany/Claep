import 'package:flutter_test/flutter_test.dart';
import 'package:claep/shared/models/background_pattern.dart';
import 'package:claep/shared/theme/pattern_colors.dart';

void main() {
  test('claep behält die heutigen Namen', () {
    expect(
      PatternVariant.values
          .map((v) => PatternColors.claepLight.byVariant(v).label),
      ['Blau', 'Rosa', 'Lime', 'Petrol', 'Grau'],
    );
  });

  test('pinkus nennt seine eigenen Farben', () {
    expect(
      PatternVariant.values
          .map((v) => PatternColors.pinkusLight.byVariant(v).label),
      ['Pink', 'Apricot', 'Flieder', 'Koralle', 'Grau'],
    );
  });

  test('lerp behält Namen und wechselt in der Mitte', () {
    final a = PatternColors.claepLight;
    final b = PatternColors.pinkusLight;
    expect(a.lerp(b, 0.2).primary.label, 'Blau');
    expect(a.lerp(b, 0.8).primary.label, 'Pink');
  });

  test('lerp springt statt Farben zu mischen', () {
    final a = PatternColors.claepLight;
    final b = PatternColors.pinkusLight;
    expect(a.lerp(b, 0.2).primary.ground, a.primary.ground);
    expect(a.lerp(b, 0.8).primary.ground, b.primary.ground);
  });
}
