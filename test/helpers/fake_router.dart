import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records navigation instead of performing it, for widgets that use
/// `context.router` in widget tests.
class FakeRouter extends Fake implements RootStackRouter {
  final pushed = <PageRouteInfo>[];
  var pops = 0;

  @override
  RootStackRouter get root => this;

  @override
  Future<T?> push<T extends Object?>(
    PageRouteInfo route, {
    OnNavigationFailure? onFailure,
  }) async {
    pushed.add(route);
    return null;
  }

  @override
  void pop<T extends Object?>([T? result]) => pops++;
}

/// Puts [router] above [child] where `context.router` looks it up.
Widget withFakeRouter(FakeRouter router, Widget child) =>
    StackRouterScope(controller: router, stateHash: 0, child: child);
