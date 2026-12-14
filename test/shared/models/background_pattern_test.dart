import 'package:flutter_test/flutter_test.dart';
import 'package:claep/shared/models/background_pattern.dart';

void main() {
  group('BackgroundPattern key', () {
    test('round-trips every size and variant', () {
      for (final size in PatternSize.values) {
        for (final variant in PatternVariant.values) {
          final pattern = BackgroundPattern(size, variant);
          expect(BackgroundPattern.fromKey(pattern.key), pattern);
        }
      }
    });

    test('is stored as size_variant', () {
      expect(
        const BackgroundPattern(PatternSize.large, PatternVariant.primary).key,
        'large_primary',
      );
    });

    test('rejects null, unknown and legacy JPG values', () {
      expect(BackgroundPattern.fromKey(null), isNull);
      expect(BackgroundPattern.fromKey('medium_primary'), isNull);
      expect(BackgroundPattern.fromKey('large_brand'), isNull);
      expect(
        BackgroundPattern.fromKey('assets/backgrounds/big_primary_light.jpg'),
        isNull,
      );
    });
  });

  group('PatternSize.zoom', () {
    test('extraSmall is the base drawing, each step zooms by ~2.2', () {
      expect(PatternSize.extraSmall.zoom, 1.0);
      expect(PatternSize.small.zoom, closeTo(2.25, 0.01));
      expect(PatternSize.large.zoom, closeTo(4.91, 0.01));
    });
  });
}
