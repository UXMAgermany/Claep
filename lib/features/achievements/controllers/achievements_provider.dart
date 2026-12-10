import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/features/achievements/controllers/achievements_controller.dart';
import 'package:claep/features/achievements/data/demo_achievements.dart';
import 'package:claep/features/achievements/models/achievement.dart';
import 'package:claep/features/achievements/models/leaderboard.dart';
import 'package:claep/features/auth/controllers/auth_provider.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';
import 'package:claep/shared/services/api_client.dart';

final achievementsControllerProvider = Provider<AchievementsController>(
  (ref) => AchievementsController(ref.watch(strapiClientProvider)),
);

/// Current user's achievement state. Rebuilds on login/logout. The demo
/// guest gets example progress; otherwise only loaded when authenticated —
/// the endpoint is user-authed; logged-out UI renders the locked catalog
/// instead.
final myAchievementsProvider = FutureProvider<List<Achievement>>((ref) async {
  if (ref.watch(demoGuestProvider)) return buildDemoAchievements();
  final isAuthenticated =
      ref.watch(authProvider.select((a) => a.isAuthenticated));
  if (!isAuthenticated) return const [];
  return ref.watch(achievementsControllerProvider).fetchMine();
});

final leaderboardsProvider = FutureProvider<List<Leaderboard>>((ref) async {
  final isAuthenticated =
      ref.watch(authProvider.select((a) => a.isAuthenticated));
  if (!isAuthenticated) return const [];
  return ref.watch(achievementsControllerProvider).fetchLeaderboards();
});
