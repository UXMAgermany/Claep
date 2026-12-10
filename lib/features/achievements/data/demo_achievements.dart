import 'package:claep/features/achievements/data/achievement_catalog.dart';
import 'package:claep/features/achievements/models/achievement.dart';

/// Example progress of the demo guest: reached tier and its threshold.
/// Thresholds must match `src/utils/achievement-config.ts` in the CMS, since
/// the same number is baked into the tier SVG.
const Map<String, ({int tier, int threshold})> _demoProgress = {
  'allgemein.erlebnishungrig': (tier: 3, threshold: 10),
  'allgemein.stimmstark': (tier: 2, threshold: 5),
  'allgemein.meinungsmutig': (tier: 1, threshold: 3),
  'jugendplatz.basketball': (tier: 2, threshold: 10),
  'special.wandelbar': (tier: 1, threshold: 1),
};

/// Shown to the demo guest instead of `GET /api/achievements/me`: every
/// catalog entry, a few unlocked, specials without progress stay hidden.
/// No date, so the detail page shows none.
List<Achievement> buildDemoAchievements() => [
      for (final MapEntry(:key, value: meta) in kAchievementCatalog.entries)
        Achievement.fromJson({
          'key': key,
          // The key prefix is the CMS category (`allgemein`, `jugendplatz`,
          // `special`).
          'category': key.split('.').first,
          'currentValue': _demoProgress[key]?.threshold ?? 0,
          'highestTier': _demoProgress[key]?.tier ?? 0,
          'tiersTotal': meta.special ? 1 : 7,
          'thresholdOfHighestTier': _demoProgress[key]?.threshold,
          'hidden': meta.special,
        }),
    ];
