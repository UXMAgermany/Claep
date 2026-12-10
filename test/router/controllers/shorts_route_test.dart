import 'package:flutter_test/flutter_test.dart';
import 'package:claep/router/controllers/app_router.gr.dart';
import 'package:claep/router/controllers/shorts_route.dart';

void main() {
  group('shortsRouteFor', () {
    test('öffnet den Shorts-Feed im News-Tab, wenn News aktiv ist', () {
      final route = shortsRouteFor('s1', newsEnabled: true);

      expect(route, isA<NewsNavigationRoute>());
      final child = route.initialChildren!.single as ShortsFeedRoute;
      expect(child.args!.initialShortsId, 's1');
    });

    test('öffnet den Shorts-Feed im Home-Tab, wenn News aus ist', () {
      final route = shortsRouteFor('s1', newsEnabled: false);

      expect(route, isA<HomeNavigationRoute>());
      final child = route.initialChildren!.single as ShortsFeedRoute;
      expect(child.args!.initialShortsId, 's1');
    });
  });
}
