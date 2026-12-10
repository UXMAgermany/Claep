import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/achievements/data/achievement_catalog.dart';
import 'package:claep/features/achievements/data/demo_achievements.dart';
import 'package:claep/features/achievements/models/achievement.dart';

void main() {
  final byKey = {for (final a in buildDemoAchievements()) a.key: a};

  test('enthält jeden Katalog-Eintrag genau einmal', () {
    expect(buildDemoAchievements(), hasLength(kAchievementCatalog.length));
    expect(byKey.keys.toSet(), kAchievementCatalog.keys.toSet());
  });

  test('freigeschaltete Beispiele mit Stufe und Schwelle aus dem CMS', () {
    void expectTier(String key, int tier, int threshold) {
      final a = byKey[key]!;
      expect(a.highestTier, tier, reason: key);
      expect(a.thresholdOfHighestTier, threshold, reason: key);
      expect(a.achievedAt, isNull, reason: key);
    }

    expectTier('allgemein.erlebnishungrig', 3, 10);
    expectTier('allgemein.stimmstark', 2, 5);
    expectTier('allgemein.meinungsmutig', 1, 3);
    expectTier('jugendplatz.basketball', 2, 10);
    expectTier('special.wandelbar', 1, 1);
  });

  test('Erfolgstext nennt die Zahl der Grafik', () {
    expect(
      achievementText(byKey['allgemein.erlebnishungrig']!),
      kAchievementCatalog['allgemein.erlebnishungrig']!.success(10),
    );
  });

  test('Kategorien kommen aus dem Schlüssel', () {
    expect(
      byKey['jugendplatz.basketball']!.category,
      AchievementCategory.jugendplatz,
    );
    expect(byKey['special.wandelbar']!.category, AchievementCategory.special);
    expect(
      byKey['allgemein.wortgewandt']!.category,
      AchievementCategory.allgemein,
    );
  });

  test('übrige Abzeichen gesperrt, übrige Specials versteckt', () {
    expect(byKey['allgemein.wortgewandt']!.isUnlocked, isFalse);
    final dazugehoerig = byKey['special.dazugehoerig']!;
    expect(dazugehoerig.isUnlocked, isFalse);
    expect(dazugehoerig.hidden, isTrue);
  });
}
