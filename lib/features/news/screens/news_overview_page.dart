import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/features/auth/controllers/auth_provider.dart';
import 'package:claep/features/news/controllers/news_filter_provider.dart';
import 'package:claep/features/news/controllers/news_provider.dart';
import 'package:claep/features/news/models/news_model.dart';
import 'package:claep/features/news/widgets/news_card.dart';
import 'package:claep/router/controllers/app_router.gr.dart';
import 'package:claep/router/models/navigation_entry.dart';
import 'package:claep/router/screens/main_page.dart';
import 'package:claep/shared/controllers/connectivity_provider.dart';
import 'package:claep/shared/controllers/group_filter_provider.dart';
import 'package:claep/shared/controllers/scroll_controller_provider.dart';
import 'package:claep/shared/controllers/seen_posts_provider.dart';
import 'package:claep/shared/extensions/padding_extension.dart';
import 'package:claep/shared/utils/badge_helper.dart';
import 'package:claep/shared/utils/date_format_helper.dart';
import 'package:claep/shared/widgets/category_dropdown.dart';
import 'package:claep/shared/widgets/connection_error_widget.dart';
import 'package:claep/shared/widgets/empty_state.dart';
import 'package:claep/features/tenant/controllers/tenant_features_provider.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/shared/widgets/group_dropdown.dart';
import 'package:claep/shared/widgets/text.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';

@RoutePage()
class NewsOverviewPage extends ConsumerStatefulWidget {
  const NewsOverviewPage({super.key});

  @override
  ConsumerState<NewsOverviewPage> createState() => _NewsOverviewPageState();
}

class _NewsOverviewPageState extends ConsumerState<NewsOverviewPage> {
  final ScrollController _scrollController = ScrollController();
  bool _isRegistered = false;
  int? _displayLimit = 5;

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

    // Reset display limit when filters change
    ref.listenManual(newsFilterProvider, (previous, next) {
      if (previous != next) {
        setState(() {
          _displayLimit = 5;
        });
      }
    });

    // Gruppen-Filter triggert eine echte Backend-Refetch (anders als der
    // Category-Filter, der client-seitig anwendet), weil die Gruppen-Sicht
    // serverseitig gegated ist.
    ref.listenManual(groupFilterProvider('news'), (previous, next) {
      if (previous == next) return;
      if (!ref.read(tenantFeaturesProvider).isEnabled(TenantFeature.groups)) {
        return;
      }
      ref.read(newsListProvider.notifier).setGroupFilter(groupDocumentId: next);
      if (mounted) {
        setState(() {
          _displayLimit = 5;
        });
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
    final selectedNewsFilters = ref.watch(newsFilterProvider);
    final newsAsyncValue = ref.watch(newsListProvider);
    final seenPosts = ref.watch(seenPostsProvider);

    if (!ref.watch(showsMemberViewProvider)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.router.replaceAll([const NewsLoggedOutRoute()]);
        }
      });
      return const Center(child: CircularProgressIndicator());
    }

    String getFilterLabel(NewsCategory filter) {
      switch (filter) {
        case NewsCategory.sport:
          return 'Sport';
        case NewsCategory.music:
          return 'Musik';
        case NewsCategory.events:
          return 'Events';
        case NewsCategory.food:
          return 'Essen';
        case NewsCategory.gaming:
          return 'Gaming';
        case NewsCategory.diy:
          return 'DIY';
        case NewsCategory.other:
          return 'Sonstiges';
      }
    }

    return RefreshIndicator(
      onRefresh: () async {
        ref.read(seenPostsProvider.notifier).flushPending();
        setState(() {
          _displayLimit = 5;
        });
        await runRefresh(
          ref,
          () => ref.read(newsListProvider.notifier).fetchInitial(silent: false),
        );
      },
      child: ListView(
        controller: _scrollController,
        scrollCacheExtent: const ScrollCacheExtent.pixels(
          500,
        ), // Limit the cache to reduce memory usage

        children: [
          SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Row(
              spacing: 8,
              children: [
                Flexible(
                  child: CategoryDropdown<NewsCategory>(
                    categories: const [
                      NewsCategory.sport,
                      NewsCategory.music,
                      NewsCategory.events,
                      NewsCategory.food,
                      NewsCategory.gaming,
                      NewsCategory.other,
                    ],
                    selectedCategories: selectedNewsFilters,
                    labelBuilder: getFilterLabel,
                    onToggle: (category) =>
                        ref.read(newsFilterProvider.notifier).toggle(category),
                  ),
                ),
                const Flexible(child: GroupDropdown(featureKey: 'news')),
              ],
            ),
          ),
          newsAsyncValue.when(
            data: (allNews) {
              final filteredNews = selectedNewsFilters.isEmpty
                  ? allNews
                  : allNews
                      .where(
                        (entry) => selectedNewsFilters.contains(entry.category),
                      )
                      .toList();

              if (filteredNews.isEmpty) {
                return EmptyState(
                  title: "Ganz schön leer hier!",
                  message: selectedNewsFilters.isEmpty
                      ? "Hier ist noch nichts los. Schau später nochmal rein, um die neuesten Beiträge und Infos zu sehen!"
                      : "Für die ausgewählten Filter gibt es keine News. Probiere andere Filter aus!",
                ).withPadding(16, 0, 16, 16);
              }

              final sortedNews = [...filteredNews]
                ..sort((a, b) => b.effectiveDate.compareTo(a.effectiveDate));

              final displayedNews = _displayLimit != null
                  ? sortedNews.take(_displayLimit!).toList()
                  : sortedNews;

              return Column(
                children: [
                  ...displayedNews.map(
                    (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: RepaintBoundary(
                        child: VisibilityDetector(
                          key: Key('news_${entry.documentId}'),
                          onVisibilityChanged: (info) {
                            if (info.visibleFraction > 0.5) {
                              ref
                                  .read(seenPostsProvider.notifier)
                                  .markAsSeen(entry.documentId);
                            }
                          },
                          child: NewsCard(
                            isNew: isNewPost(
                              documentId: entry.documentId,
                              createdAt: entry.createdAt,
                              seenPosts: seenPosts,
                              isLoaded:
                                  ref.read(seenPostsProvider.notifier).isLoaded,
                              firstLoginAt: ref
                                  .read(seenPostsProvider.notifier)
                                  .firstLoginAt,
                            ),
                            header: entry.title,
                            subhead: entry.subTitle,
                            date: DateFormatHelper.formatDate(entry.createdAt),
                            author: entry.author,
                            imageUrl: entry.imageUrl,
                            category: entry.category,
                            viewCount: entry.viewCount,
                            isCLAEPAdmin: authState.user?.isCLAEPAdmin ?? false,
                            scopeGroupName: entry.scopeGroupName,
                            onTap: () {
                              context.router.push(
                                NewsDetailRoute(newsEntry: entry),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (_displayLimit != null &&
                      sortedNews.length > _displayLimit!)
                    TextButton(
                      onPressed: () {
                        setState(() {
                          if (_displayLimit == 5) {
                            _displayLimit = 15;
                          } else {
                            _displayLimit = null;
                          }
                        });
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add, size: 20),
                          const SizedBox(width: 4),
                          LabelLarge(
                            text: _displayLimit == 5
                                ? 'Mehr laden'
                                : 'Alle laden',
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ],
                      ),
                    ),
                ],
              ).withPaddingX(16);
            },
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(32.0),
                child: CircularProgressIndicator(),
              ),
            ),
            error: (error, stack) => Center(
              child: ConnectionErrorWidget(
                errorMessage: error.toString(),
                onRetry: () => ref.invalidate(newsListProvider),
              ),
            ).withPaddingX(16),
          ),
        ],
      ),
    );
  }
}
