import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/features/auth/controllers/auth_provider.dart';
import 'package:claep/features/home/widgets/demo_welcome_card.dart';
import 'package:claep/features/home/controllers/home_preview_providers.dart';
import 'package:claep/features/home/controllers/home_selectors.dart';
import 'package:claep/features/home/widgets/home_section.dart';
import 'package:claep/features/news/controllers/wifi_password_provider.dart';
import 'package:claep/features/news/widgets/news_card.dart';
import 'package:claep/features/news/widgets/wifi_password_banner.dart';
import 'package:claep/features/news/widgets/wifi_password_dismiss_sheet.dart';
import 'package:claep/features/shorts/controllers/shorts_provider.dart';
import 'package:claep/features/surveys/controllers/surveys_provider.dart';
import 'package:claep/features/surveys/data/demo_survey_votes.dart';
import 'package:claep/features/surveys/widgets/survey_card.dart';
import 'package:claep/features/tenant/controllers/tenant_features_provider.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/router/controllers/app_router.gr.dart';
import 'package:claep/router/models/navigation_entry.dart';
import 'package:claep/router/screens/main_page.dart';
import 'package:claep/shared/controllers/connectivity_provider.dart';
import 'package:claep/shared/controllers/scroll_controller_provider.dart';
import 'package:claep/shared/controllers/seen_posts_provider.dart';
import 'package:claep/shared/extensions/padding_extension.dart';
import 'package:claep/shared/utils/badge_helper.dart';
import 'package:claep/shared/utils/date_format_helper.dart';
import 'package:claep/shared/widgets/event_card_wrapper.dart';
import 'package:claep/shared/widgets/claep_bottom_sheet.dart';
import 'package:claep/shared/widgets/empty_state.dart';
import 'package:claep/shared/widgets/shorts_preview_section.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';

@RoutePage()
class HomeOverviewPage extends ConsumerStatefulWidget {
  const HomeOverviewPage({super.key});

  @override
  ConsumerState<HomeOverviewPage> createState() => _HomeOverviewPageState();
}

class _HomeOverviewPageState extends ConsumerState<HomeOverviewPage> {
  static const _wifiDismissDialogPrefsKey = 'wifiPasswordDismissDialogSkip';
  static const _dismissedWifiPasswordKey = 'dismissedWifiPassword';
  final ScrollController _scrollController = ScrollController();
  bool _isRegistered = false;
  bool _wifiPasswordBannerDismissed = false;

  @override
  void initState() {
    super.initState();
    // Register scroll controller for the Home tab.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(scrollControllerProvider.notifier).registerController(
              tabIndexOf(NavigationElement.home),
              _scrollController,
            );
        _isRegistered = true;
      }
    });

    // Reconcile the WiFi banner against the dismissed-password pref, both on the
    // current value (fireImmediately) and on every later change. Replaces a
    // former per-build check that ran the same async prefs read on every rebuild.
    // The WLAN banner belongs to news; without news nothing is loaded.
    if (ref.read(tenantFeaturesProvider).isEnabled(TenantFeature.news)) {
      ref.listenManual(wifiPasswordProvider, (previous, next) {
        next.whenData((wifiPassword) async {
          final prefs = await SharedPreferences.getInstance();
          final dismissedPassword = prefs.getString(_dismissedWifiPasswordKey);

          // If there's a dismissed password stored and it's different from current, show banner again
          if (dismissedPassword != null &&
              dismissedPassword != wifiPassword.password) {
            // Clear the dismissed password key so banner appears
            await prefs.remove(_dismissedWifiPasswordKey);
            if (mounted) {
              setState(() {
                _wifiPasswordBannerDismissed = false;
              });
            }
          } else if (dismissedPassword != null &&
              dismissedPassword == wifiPassword.password) {
            // Password is the same as dismissed one, keep it hidden
            if (mounted) {
              setState(() {
                _wifiPasswordBannerDismissed = true;
              });
            }
          }
        });
      }, fireImmediately: true);
    }
  }

  @override
  void dispose() {
    if (_isRegistered) {
      try {
        ref.read(scrollControllerProvider.notifier).unregisterController(
              tabIndexOf(NavigationElement.home),
              _scrollController,
            );
      } catch (_) {
        // Widget already disposed, skip unregistration
      }
    }
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _handleWifiPasswordDismiss() async {
    // Check if user has opted out of showing the dialog
    final prefs = await SharedPreferences.getInstance();
    final skipDialog = prefs.getBool(_wifiDismissDialogPrefsKey) ?? false;

    // Get current password to save it
    final wifiPasswordAsync = ref.read(wifiPasswordProvider);
    String? currentPassword;
    wifiPasswordAsync.whenData((wifiPassword) {
      currentPassword = wifiPassword.password;
    });

    if (skipDialog) {
      // Directly dismiss without showing dialog
      setState(() {
        _wifiPasswordBannerDismissed = true;
      });
      // Save the dismissed password
      if (currentPassword != null) {
        await prefs.setString(_dismissedWifiPasswordKey, currentPassword!);
      }
      return;
    }

    // Show confirmation bottom sheet
    if (!mounted) return;
    final result = await showClaepBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const WifiPasswordDismissSheet(),
    );

    // Handle result
    if (result != null && result['confirmed'] == true) {
      setState(() {
        _wifiPasswordBannerDismissed = true;
      });

      // Save the dismissed password
      if (currentPassword != null) {
        await prefs.setString(_dismissedWifiPasswordKey, currentPassword!);
      }

      // Save "don't show again" preference if checked
      if (result['dontShowAgain'] == true) {
        await prefs.setBool(_wifiDismissDialogPrefsKey, true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final features = ref.watch(tenantFeaturesProvider);
    final newsOn = features.isEnabled(TenantFeature.news);
    final shortsOn = features.isEnabled(TenantFeature.shorts);
    final eventsOn = features.isEnabled(TenantFeature.events);
    final surveysOn = features.isEnabled(TenantFeature.surveys);
    final isAuthenticated =
        ref.watch(authProvider.select((auth) => auth.isAuthenticated));
    final isDemoGuest = ref.watch(demoGuestProvider);
    // WLAN is for members only, like in the profile settings.
    final wifiPasswordAsyncValue =
        newsOn && isAuthenticated ? ref.watch(wifiPasswordProvider) : null;

    if (!ref.watch(showsMemberViewProvider)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.router.replaceAll([const HomeLoggedOutRoute()]);
        }
      });
      return const Center(child: CircularProgressIndicator());
    }

    final tabs = AutoTabsRouter.of(context);

    return RefreshIndicator(
      onRefresh: () async {
        ref.read(seenPostsProvider.notifier).flushPending();
        if (surveysOn) {
          ref.read(surveysListProvider.notifier).clearVotedInSession();
        }
        await runRefresh(ref, () async {
          await Future.wait([
            if (newsOn)
              ref
                  .read(homeNewsPreviewProvider.notifier)
                  .fetchInitial(silent: false),
            if (shortsOn) ref.read(shortsListProvider.notifier).refresh(),
            if (eventsOn)
              ref
                  .read(homeEventsPreviewProvider.notifier)
                  .fetchInitial(silent: false),
            if (surveysOn)
              ref
                  .read(surveysListProvider.notifier)
                  .fetchInitial(silent: false),
            if (newsOn) ref.refresh(wifiPasswordProvider.future),
          ]);
        });
      },
      child: ListView(
        controller: _scrollController,
        scrollCacheExtent: const ScrollCacheExtent.pixels(
          500,
        ), // Limit the cache to reduce memory usage
        children: [
          const SizedBox(height: 16),
          if (isDemoGuest) ...[
            const DemoWelcomeCard().withPaddingX(16),
            const SizedBox(height: 16),
          ],
          if (!hasHomeContent(features))
            const EmptyState().withPaddingX(16),
          // WiFi password card (dismissible) — exklusiv auf Home
          if (wifiPasswordAsyncValue != null && !_wifiPasswordBannerDismissed)
            wifiPasswordAsyncValue.when(
              data: (wifiPassword) {
                return WifiPasswordBanner(
                  wifiPassword: wifiPassword,
                  onDismiss: _handleWifiPasswordDismiss,
                ).withPaddingX(16);
              },
              loading: () => Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(child: CircularProgressIndicator()),
              ),
              error: (error, stack) => Container(),
            ),
          if (wifiPasswordAsyncValue != null && !_wifiPasswordBannerDismissed)
            const SizedBox(height: 16),
          if (shortsOn)
            ShortsPreviewSection(
              onShortTap: (index) {
                context.router.push(ShortsFeedRoute(initialIndex: index));
              },
            ).withPaddingX(16),
          if (newsOn) _buildNewsSection(context, tabs),
          if (eventsOn) _buildEventsSection(context, tabs),
          if (surveysOn) _buildSurveysSection(context, tabs),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildNewsSection(BuildContext context, TabsRouter tabs) {
    final seenPosts = ref.watch(seenPostsProvider);
    final authState = ref.watch(authProvider);

    return HomeSection(
      title: 'News',
      items: ref.watch(homeNewsPreviewProvider),
      select: latestNews,
      seeAllLabel: 'Alle News',
      onSeeAll: () => switchToTab(
        ref,
        tabs,
        tabIndexOf(NavigationElement.news),
        resetStack: true,
      ),
      itemBuilder: (entry) => Padding(
        padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
        child: RepaintBoundary(
          child: VisibilityDetector(
            key: Key('home_news_${entry.documentId}'),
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
                isLoaded: ref.read(seenPostsProvider.notifier).isLoaded,
                firstLoginAt: ref.read(seenPostsProvider.notifier).firstLoginAt,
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
                context.router.push(NewsDetailRoute(newsEntry: entry));
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEventsSection(BuildContext context, TabsRouter tabs) {
    final seenPosts = ref.watch(seenPostsProvider);

    return HomeSection(
      title: 'Events',
      items: ref.watch(homeEventsPreviewProvider),
      select: upcomingEvents,
      seeAllLabel: 'Alle Events',
      onSeeAll: () => switchToTab(
        ref,
        tabs,
        tabIndexOf(NavigationElement.events),
        resetStack: true,
      ),
      itemBuilder: (event) => VisibilityDetector(
        key: Key('home_event_${event.documentId}'),
        onVisibilityChanged: (info) {
          if (info.visibleFraction > 0.5) {
            ref.read(seenPostsProvider.notifier).markAsSeen(event.documentId);
          }
        },
        child: EventCardWrapper(
          event: event,
          isNew: isNewPost(
            documentId: event.documentId,
            createdAt: event.createdAt,
            seenPosts: seenPosts,
            isLoaded: ref.read(seenPostsProvider.notifier).isLoaded,
            firstLoginAt: ref.read(seenPostsProvider.notifier).firstLoginAt,
          ),
          padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
          onTap: () => context.router.push(EventDetailRoute(eventEntry: event)),
        ),
      ),
    );
  }

  Widget _buildSurveysSection(BuildContext context, TabsRouter tabs) {
    final seenPosts = ref.watch(seenPostsProvider);
    final isDemoGuest = ref.watch(demoGuestProvider);
    final authState = ref.watch(authProvider);
    final userId = authState.user?.id;
    final isCLAEPAdmin = authState.user?.isCLAEPAdmin ?? false;

    return HomeSection(
      title: 'Umfragen',
      items: ref.watch(surveysListProvider),
      select: latestSurveys,
      seeAllLabel: 'Alle Umfragen',
      onSeeAll: () => switchToTab(
        ref,
        tabs,
        tabIndexOf(NavigationElement.surveys),
        resetStack: true,
      ),
      itemBuilder: (survey) => Padding(
        padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
        child: VisibilityDetector(
          key: Key('home_survey_${survey.documentId}'),
          onVisibilityChanged: (info) {
            if (info.visibleFraction > 0.5) {
              final alreadySeen =
                  ref.read(persistedPostsProvider).contains(survey.documentId);
              if (!alreadySeen && userId != null) {
                ref
                    .read(surveysListProvider.notifier)
                    .incrementViewCount(survey.documentId);
                ref
                    .read(surveysControllerProvider)
                    .incrementViewCount(survey.documentId);
              }
              ref
                  .read(seenPostsProvider.notifier)
                  .markAsSeen(survey.documentId);
            }
          },
          child: SurveyCard(
            surveyEntry: survey,
            userId: surveyCardUserId(
              survey,
              userId: userId,
              isDemoGuest: isDemoGuest,
            ),
            isCLAEPAdmin: isCLAEPAdmin,
            isNew: isNewPost(
              documentId: survey.documentId,
              createdAt: survey.createdAt,
              seenPosts: seenPosts,
              isLoaded: ref.read(seenPostsProvider.notifier).isLoaded,
              firstLoginAt: ref.read(seenPostsProvider.notifier).firstLoginAt,
            ),
          ),
        ),
      ),
    );
  }
}
