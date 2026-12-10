import 'package:flutter_test/flutter_test.dart';
import 'package:claep/shared/utils/validators.dart';

void main() {
  group('isValidEmail', () {
    test('akzeptiert übliche Adressen', () {
      expect(isValidEmail('kim@example.org'), isTrue);
      expect(isValidEmail('kim.muster+claep@example.org'), isTrue);
    });

    test('akzeptiert lange Endungen', () {
      expect(isValidEmail('kim@verein.museum'), isTrue);
    });

    test('ignoriert Leerzeichen am Rand', () {
      expect(isValidEmail(' kim@example.org '), isTrue);
    });

    test('lehnt Unvollständiges ab', () {
      for (final value in ['', 'kim', 'kim@', '@x.de', 'kim@x', 'kim @x.de']) {
        expect(isValidEmail(value), isFalse, reason: value);
      }
    });
  });
}
