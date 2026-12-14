import 'package:auto_route/auto_route.dart';
import 'package:claep/router/controllers/app_router.gr.dart';

/// Sends the user to the Gemeinde selection while none is chosen.
class TenantGuard extends AutoRouteGuard {
  TenantGuard(this._hasTenant);

  final bool Function() _hasTenant;

  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    if (_hasTenant()) {
      resolver.next(true);
    } else {
      resolver.redirectUntil(const TenantSelectionRoute());
    }
  }
}
