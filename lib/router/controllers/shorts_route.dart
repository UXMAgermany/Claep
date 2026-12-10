import 'package:auto_route/auto_route.dart';
import 'package:claep/router/controllers/app_router.gr.dart';

/// Route to the shorts feed. Shorts live in the News tab, which is hidden when
/// the Gemeinde has news disabled — then the feed opens in the Home tab.
PageRouteInfo shortsRouteFor(String? shortsId, {required bool newsEnabled}) {
  final feed = ShortsFeedRoute(initialShortsId: shortsId);
  return newsEnabled
      ? NewsNavigationRoute(children: [feed])
      : HomeNavigationRoute(children: [feed]);
}
