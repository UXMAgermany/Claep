import 'package:auto_route/auto_route.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/features/auth/controllers/auth_provider.dart';
import 'package:claep/router/controllers/app_router.gr.dart';

class ClaepAdminGuard extends AutoRouteGuard {
  final WidgetRef ref;

  ClaepAdminGuard(this.ref);

  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    final authState = ref.read(authProvider);
    if (!authState.isAuthenticated) {
      resolver.redirectUntil(AuthRoute());
      return;
    }
    if (authState.user?.isCLAEPAdmin ?? false) {
      resolver.next(true);
    } else {
      resolver.next(false);
    }
  }
}
