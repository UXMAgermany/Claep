import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/achievements/controllers/achievements_provider.dart';
import 'package:claep/features/achievements/data/achievement_catalog.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';

void main() {
  test('Demo-Gast bekommt die Beispiel-Abzeichen ohne API-Aufruf', () async {
    final container = ProviderContainer(
      overrides: [demoGuestProvider.overrideWithValue(true)],
    );
    addTearDown(container.dispose);

    final achievements = await container.read(myAchievementsProvider.future);

    expect(achievements, hasLength(kAchievementCatalog.length));
    expect(
      achievements.where((a) => a.isUnlocked).map((a) => a.key).toSet(),
      {
        'allgemein.erlebnishungrig',
        'allgemein.stimmstark',
        'allgemein.meinungsmutig',
        'jugendplatz.basketball',
        'special.wandelbar',
      },
    );
  });
}
