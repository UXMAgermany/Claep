import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/auth/controllers/hidden_login_trigger.dart';

void main() {
  late DateTime now;
  late HiddenLoginTrigger trigger;

  setUp(() {
    now = DateTime(2026, 10, 13, 12);
    trigger = HiddenLoginTrigger(now: () => now);
  });

  bool tapAfter(Duration gap) {
    now = now.add(gap);
    return trigger.registerTap();
  }

  test('7 Taps innerhalb von 3 Sekunden lösen aus', () {
    final results = [
      for (var i = 0; i < 7; i++) tapAfter(const Duration(milliseconds: 300)),
    ];
    expect(results, [false, false, false, false, false, false, true]);
  });

  test('6 Taps lösen nicht aus', () {
    for (var i = 0; i < 6; i++) {
      expect(tapAfter(const Duration(milliseconds: 300)), isFalse);
    }
  });

  test('zu langsame Taps lösen nicht aus', () {
    for (var i = 0; i < 10; i++) {
      expect(tapAfter(const Duration(milliseconds: 600)), isFalse);
    }
  });

  test('nach dem Auslösen beginnt die Zählung neu', () {
    for (var i = 0; i < 7; i++) {
      tapAfter(const Duration(milliseconds: 100));
    }
    expect(tapAfter(const Duration(milliseconds: 100)), isFalse);
  });
}
