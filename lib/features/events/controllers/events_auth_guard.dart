import 'package:auto_route/auto_route.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/router/controllers/app_router.gr.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';

class EventsAuthGuard extends AutoRouteGuard {
  final WidgetRef ref;

  EventsAuthGuard(this.ref);

  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    if (ref.read(showsMemberViewProvider)) {
      resolver.next(true); // allow navigation to authenticated events page
    } else {
      resolver.redirectUntil(const EventsLoggedOutRoute());
    }
  }
}
