import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/router/controllers/app_router.gr.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';

@RoutePage()
class NewsNavigationPage extends ConsumerStatefulWidget {
  const NewsNavigationPage({super.key});

  @override
  ConsumerState<NewsNavigationPage> createState() => _NewsNavigationPageState();
}

class _NewsNavigationPageState extends ConsumerState<NewsNavigationPage> {
  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(showsMemberViewProvider, (previous, next) {
      if (next && previous == false) {
        context.router.replaceAll([const NewsOverviewRoute()]);
      } else if (!next && previous == true) {
        context.router.replaceAll([const NewsLoggedOutRoute()]);
      }
    });

    return const AutoRouter();
  }
}
