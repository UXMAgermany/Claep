import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/router/controllers/app_router.gr.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';

@RoutePage()
class HomeNavigationPage extends ConsumerStatefulWidget {
  const HomeNavigationPage({super.key});

  @override
  ConsumerState<HomeNavigationPage> createState() => _HomeNavigationPageState();
}

class _HomeNavigationPageState extends ConsumerState<HomeNavigationPage> {
  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(showsMemberViewProvider, (previous, next) {
      if (next && previous == false) {
        context.router.replaceAll([const HomeOverviewRoute()]);
      } else if (!next && previous == true) {
        context.router.replaceAll([const HomeLoggedOutRoute()]);
      }
    });
    return const AutoRouter();
  }
}
