import 'package:auto_route/auto_route.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/features/auth/controllers/auth_provider.dart';
import 'package:claep/features/groups/controllers/groups_provider.dart';
import 'package:claep/router/controllers/app_router.gr.dart';

/// Guard for News/Events/Surveys create routes: allows JUZ admins
/// (`isCLAEPAdmin`) and group admins through, rejects everyone else.
///
/// Defense in depth — the backends' `beforeCreate` lifecycle hooks reject
/// unauthorized scopes with 403 anyway; this only stops reaching the page
/// via deep link.
class ContentCreateGuard extends AutoRouteGuard {
  final WidgetRef ref;

  ContentCreateGuard(this.ref);

  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    final authState = ref.read(authProvider);
    if (!authState.isAuthenticated) {
      resolver.redirectUntil(AuthRoute());
      return;
    }
    if (ref.read(canCreateScopedContentProvider)) {
      resolver.next(true);
    } else {
      resolver.next(false);
    }
  }
}
