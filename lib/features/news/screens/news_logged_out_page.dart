import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/features/auth/controllers/auth_provider.dart';
import 'package:claep/features/news/controllers/news_provider.dart';
import 'package:claep/features/news/widgets/news_card.dart';
import 'package:claep/router/controllers/app_router.gr.dart';
import 'package:claep/router/models/navigation_entry.dart';
import 'package:claep/router/screens/main_page.dart';
import 'package:claep/shared/controllers/scroll_controller_provider.dart';
import 'package:claep/shared/extensions/padding_extension.dart';
import 'package:claep/shared/utils/date_format_helper.dart';
import 'package:claep/shared/widgets/empty_state.dart';
import 'package:claep/shared/widgets/login_required_dialog.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';

@RoutePage()
class NewsLoggedOutPage extends ConsumerStatefulWidget {
  const NewsLoggedOutPage({super.key});

  @override
  ConsumerState<NewsLoggedOutPage> createState() => _NewsLoggedOutPageState();
}

class _NewsLoggedOutPageState extends ConsumerState<NewsLoggedOutPage> {
  final ScrollController _scrollController = ScrollController();
  bool _isRegistered = false;

  @override
  void initState() {
    super.initState();
    // Register scroll controller for News tab (index 0)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(scrollControllerProvider.notifier).registerController(
              tabIndexOf(NavigationElement.news),
              _scrollController,
            );
        _isRegistered = true;
      }
    });
  }

  @override
  void dispose() {
    if (_isRegistered) {
      try {
        ref.read(scrollControllerProvider.notifier).unregisterController(
              tabIndexOf(NavigationElement.news),
              _scrollController,
            );
      } catch (_) {
        // Widget already disposed, skip unregistration
      }
    }
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final newsAsyncValue = ref.watch(newsListProvider);

    if (ref.watch(showsMemberViewProvider)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.router.replaceAll([const NewsOverviewRoute()]);
      });
    }

    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(newsListProvider.notifier).refresh();
      },
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // News cards
                newsAsyncValue.when(
                  data: (newsList) {
                    if (newsList.isEmpty) {
                      return SizedBox(height: 200, child: EmptyState());
                    }
                    // Display up to 3 news items
                    final displayNews = newsList.take(3).toList();
                    return Column(
                      children: displayNews
                          .map(
                            (entry) => RepaintBoundary(
                              child: NewsCard(
                                header: entry.title,
                                subhead: entry.subTitle,
                                date: DateFormatHelper.formatDate(
                                  entry.createdAt,
                                ),
                                author: entry.author,
                                imageUrl: entry.imageUrl,
                                category: entry.category,
                                scopeGroupName: entry.scopeGroupName,
                                onTap: () {
                                  if (!authState.isAuthenticated) {
                                    LoginRequiredDialog.show(
                                      context,
                                      message:
                                          'Melde dich an und entdecke alle unsere Inhalte!',
                                    );
                                    return;
                                  }
                                  context.router.push(
                                    NewsDetailRoute(newsEntry: entry),
                                  );
                                },
                              ).withPaddingBottom(8),
                            ),
                          )
                          .toList(),
                    );
                  },
                  loading: () => const SizedBox(
                    height: 200,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (error, stack) => SizedBox(
                    height: 256,
                    child: Stack(
                      children: [
                        // Main content
                        Center(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Spacer(),
                              const SizedBox(height: 16),
                              // Message
                              Text(
                                error.toString(),
                                style: Theme.of(context).textTheme.titleSmall,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              // Retry Button
                              Center(
                                child: FilledButton(
                                  onPressed: () =>
                                      ref.invalidate(newsListProvider),
                                  child: const Text('Nochmal probieren'),
                                ),
                              ),
                              const Spacer(),
                              const SizedBox(height: 100), // Space for the star
                            ],
                          ),
                        ),
                        // Sad star illustration - positioned on the right
                        Positioned(
                          bottom: 0,
                          right: -48,
                          child: Image.asset(
                            'assets/banners/sad_star.png',
                            width: 140,
                            height: 140,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
