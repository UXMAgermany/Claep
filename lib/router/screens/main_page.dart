import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:claep/features/achievements/controllers/scan_launcher.dart';
import 'package:claep/features/auth/controllers/auth_provider.dart';
import 'package:claep/features/tenant/controllers/tenant_features_provider.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/features/tenant/models/tenant_features.dart';
import 'package:claep/router/controllers/app_router.gr.dart';
import 'package:claep/router/models/navigation_entry.dart';
import 'package:claep/router/widgets/main_app_bar.dart';
import 'package:claep/router/widgets/main_app_drawer.dart';
import 'package:claep/shared/controllers/background_provider.dart';
import 'package:claep/shared/widgets/page_backdrop.dart';
import 'package:claep/shared/controllers/seen_posts_provider.dart';
import 'package:claep/shared/extensions/padding_extension.dart';
import 'package:claep/shared/widgets/connectivity_wrapper.dart';
import 'package:claep/shared/widgets/responsive_content_wrapper.dart';
import 'package:claep/shared/widgets/demo_locked.dart';

/// Read by ShortsFeedPage to pause videos when the user leaves the News tab.
final currentTabIndexProvider = StateProvider<int>((ref) => 0);

String mapNavigationLabel(NavigationElement type) {
  switch (type) {
    case NavigationElement.home:
      return "Home";
    case NavigationElement.news:
      return "News";
    case NavigationElement.events:
      return "Events";
    case NavigationElement.surveys:
      return "Umfragen";
    case NavigationElement.achievements:
      return "Achievements";
    case NavigationElement.groups:
      return "Gruppen";
    case NavigationElement.profile:
      return "Profil";
    case NavigationElement.help:
      return "Hilfen";
  }
}

Icon mapNavigationIcon(NavigationElement type, bool isActive) {
  switch (type) {
    case NavigationElement.home:
      return isActive ? Icon(Icons.home) : Icon(Icons.home_outlined);
    case NavigationElement.news:
      return isActive ? Icon(Icons.article) : Icon(Icons.article_outlined);
    case NavigationElement.events:
      return isActive ? Icon(Icons.event) : Icon(Icons.event);
    case NavigationElement.surveys:
      return isActive
          ? Icon(Icons.leaderboard)
          : Icon(Icons.leaderboard_outlined);
    case NavigationElement.achievements:
      return isActive
          ? Icon(Icons.emoji_events)
          : Icon(Icons.emoji_events_outlined);
    case NavigationElement.groups:
      return isActive ? Icon(Icons.groups) : Icon(Icons.groups_outlined);
    case NavigationElement.profile:
      return isActive ? Icon(Icons.person_2) : Icon(Icons.person_2_outlined);
    case NavigationElement.help:
      return isActive ? Icon(Icons.handshake) : Icon(Icons.handshake_outlined);
  }
}

List<NavigationElement> firstLevelDestinations = [
  NavigationElement.home,
  NavigationElement.news,
  NavigationElement.events,
  NavigationElement.surveys,
  NavigationElement.achievements,
  NavigationElement.groups,
  NavigationElement.help,
  NavigationElement.profile,
];

/// Resolves a [NavigationElement]'s tab index from [firstLevelDestinations];
/// use it instead of hardcoding indices so lookups survive menu reordering.
int tabIndexOf(NavigationElement element) =>
    firstLevelDestinations.indexOf(element);

/// The tenant area behind a main tab; null for tabs every Gemeinde has.
TenantFeature? featureOf(NavigationElement element) => switch (element) {
      NavigationElement.news => TenantFeature.news,
      NavigationElement.events => TenantFeature.events,
      NavigationElement.surveys => TenantFeature.surveys,
      NavigationElement.achievements => TenantFeature.achievements,
      NavigationElement.groups => TenantFeature.groups,
      NavigationElement.home ||
      NavigationElement.profile ||
      NavigationElement.help =>
        null,
    };

/// Whether the drawer offers [element]. Tabs stay registered either way, so
/// indices from [tabIndexOf] keep working.
bool isDestinationVisible(
  NavigationElement element,
  TenantFeatures features,
) {
  final feature = featureOf(element);
  return feature == null || features.isEnabled(feature);
}

/// Switches to another main tab. [resetStack] also pops the target to its root
/// — the Home „Alle …" buttons use it to avoid landing on an old detail page;
/// the drawer deliberately leaves the stack in place.
void switchToTab(
  WidgetRef ref,
  TabsRouter tabsRouter,
  int index, {
  bool resetStack = false,
}) {
  if (index == tabsRouter.activeIndex) return;
  ref.read(seenPostsProvider.notifier).flushPending();
  ref.read(currentTabIndexProvider.notifier).state = index;
  tabsRouter.setActiveIndex(index);
  if (resetStack) {
    tabsRouter.stackRouterOfIndex(index)?.popUntilRoot();
  }
}

/// AppBar title for sub-routes that rely on the central [MainAppBar]; null when
/// the sub-route brings its own AppBar.
String? _appBarTitleForSubRoute(String? routeName) {
  switch (routeName) {
    case LoginRoute.name:
      return 'Einloggen';
    case RegisterRoute.name:
      return 'Erstelle deinen Account';
    default:
      return null;
  }
}

/// Logged-out content routes bring no AppBar but can be pushed over an overview
/// (canPop=true), so the MainAppBar must not be hidden on `canPop` for them.
bool _isContentRouteNeedingAppBar(String? routeName) {
  switch (routeName) {
    case HomeLoggedOutRoute.name:
    case NewsLoggedOutRoute.name:
    case EventsLoggedOutRoute.name:
    case SurveysLoggedOutRoute.name:
      return true;
    default:
      return false;
  }
}

/// Tab-root routes render body-only and must show the central [MainAppBar] even
/// when the stack reports canPop (e.g. a stale logged-out route left underneath
/// after cold-start login would otherwise hide the AppBar and side menu).
bool _isTabRootRoute(String? routeName) {
  switch (routeName) {
    case HomeOverviewRoute.name:
    case NewsOverviewRoute.name:
    case EventsOverviewRoute.name:
    case SurveysOverviewRoute.name:
    case AchievementsLandingRoute.name:
    case GroupsOverviewRoute.name:
    case HelpRoute.name:
    case ProfileRoute.name:
      return true;
    default:
      return false;
  }
}

/// Whether the central [MainAppBar] shows for the active route. Pure so the
/// gate is unit-testable.
bool shouldShowMainAppBar(String? routeName, {required bool canPop}) {
  if (!canPop) return true;
  if (_appBarTitleForSubRoute(routeName) != null) return true;
  if (_isContentRouteNeedingAppBar(routeName)) return true;
  if (_isTabRootRoute(routeName)) return true;
  return false;
}

@RoutePage()
class MainPage extends ConsumerStatefulWidget {
  const MainPage({super.key});

  @override
  ConsumerState<MainPage> createState() => _MainPageState();
}

class _MainPageState extends ConsumerState<MainPage> {
  static const List<PageRouteInfo> _tabs = <PageRouteInfo>[
    HomeNavigationRoute(),
    NewsNavigationRoute(),
    EventsNavigationRoute(),
    SurveysNavigationRoute(),
    AchievementsNavigationRoute(),
    GroupsNavigationRoute(),
    HelpNavigationRoute(),
    ProfileNavigationRoute(),
  ];

  // Order must mirror `_tabs` and the `initial: true` children in
  // app_router.dart. Used to reset each tab's substack on login.
  static const List<PageRouteInfo> _tabInitialChildren = <PageRouteInfo>[
    HomeOverviewRoute(),
    NewsOverviewRoute(),
    EventsOverviewRoute(),
    SurveysOverviewRoute(),
    AchievementsLandingRoute(),
    GroupsOverviewRoute(),
    HelpRoute(),
    ProfileRoute(),
  ];

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool _initialIndexSet = false;
  TabsRouter? _tabsRouter;

  @override
  Widget build(BuildContext context) {
    // Reset all tab substacks on the logged-out → logged-in transition: the
    // logout flow pushes AuthRoute into the Profile substack, which survives a
    // root replaceAll([MainRoute()]) and would keep showing AuthPage after login.
    // `stackRouterOfIndex(i)` is null for never-activated tabs (lazy) — those
    // have no stale routes, so the `?.` is deliberate.
    ref.listen<bool>(
      authProvider.select((auth) => auth.isAuthenticated),
      (previous, next) {
        if (previous == false && next == true) {
          final tabs = _tabsRouter;
          if (tabs == null) return;
          for (var i = 0; i < _tabs.length; i++) {
            tabs
                .stackRouterOfIndex(i)
                ?.replaceAll([_tabInitialChildren[i]]);
          }
        }
      },
    );

    // An area disappeared in the background refresh: leave wherever the user
    // is (also detail pages opened from Home) and start over on Home.
    ref.listen<TenantFeatures>(tenantFeaturesProvider, (previous, next) {
      if (previous == null || previous.removedIn(next).isEmpty) return;
      final tabs = _tabsRouter;
      if (tabs == null) return;
      final home = tabIndexOf(NavigationElement.home);
      switchToTab(ref, tabs, home);
      tabs.stackRouterOfIndex(home)?.popUntilRoot();
    });

    final brightness = Theme.of(context).brightness;
    final pattern = ref.watch(backgroundProvider).resolve(brightness);

    final isAuthenticated = ref.watch(authProvider).isAuthenticated;

    return AutoTabsRouter(
      key: const PageStorageKey('main_tabs'),
      routes: _tabs,
      builder: (context, child) {
        final tabs = AutoTabsRouter.of(context);
        _tabsRouter = tabs;

        if (!_initialIndexSet) {
          _initialIndexSet = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              if (tabs.activeIndex != 0) {
                tabs.setActiveIndex(0);
              }
            }
          });
        }

        final activeTab = firstLevelDestinations[tabs.activeIndex];
        final activeStack = tabs.stackRouterOfIndex(tabs.activeIndex);

        return AnimatedBuilder(
          animation: activeStack ?? const AlwaysStoppedAnimation<double>(0),
          builder: (innerCtx, _) {
            final canPop = activeStack?.canPop() ?? false;
            final currentRouteName = activeStack?.current.name;
            final subRouteTitle = _appBarTitleForSubRoute(currentRouteName);
            final showMainAppBar =
                shouldShowMainAppBar(currentRouteName, canPop: canPop);
            return PopScope(
              canPop: false,
              onPopInvokedWithResult: (didPop, _) {
                if (didPop) return;
                final stackRouter = tabs.stackRouterOfIndex(tabs.activeIndex);
                if (stackRouter != null && stackRouter.canPop()) {
                  stackRouter.maybePop();
                } else if (tabs.activeIndex != 0) {
                  ref.read(currentTabIndexProvider.notifier).state = 0;
                  tabs.setActiveIndex(0);
                } else {
                  SystemNavigator.pop();
                }
              },
              child: Scaffold(
                key: _scaffoldKey,
                extendBodyBehindAppBar: pattern != null,
                appBar: showMainAppBar
                    ? MainAppBar(
                        activeTab: activeTab,
                        titleOverride: subRouteTitle,
                        actions: subRouteTitle == null
                            ? _appBarActions(
                                innerCtx,
                                activeTab,
                                isAuthenticated: isAuthenticated,
                              )
                            : null,
                      )
                    : null,
                drawer: const MainAppDrawer(),
                // On pushed pages the left-edge swipe must reach the
                // Cupertino back gesture instead of opening the drawer.
                drawerEnableOpenDragGesture: !canPop,
                body: Stack(
                  children: [
                    const Positioned.fill(child: PageBackdrop()),
                    Builder(builder: (innerCtx2) {
                      final useManualTopPadding =
                          pattern != null && !canPop;
                      final content = ResponsiveContentWrapper(
                        maxWidth: 700,
                        child: child,
                      );
                      // Reserve the bottom system inset only for tab roots —
                      // the overview lists (no PatternAwareScaffold) would be
                      // cut off edge-to-edge (targetSdk 36). Pushed sub-routes
                      // (canPop) handle it themselves or are full-bleed (shorts).
                      final wrapped = canPop
                          ? content
                          : SafeArea(
                              top: false,
                              left: false,
                              right: false,
                              child: content,
                            );
                      // Keep the offline banner inside the padded area so it
                      // sits below the app bar, not behind it, when the body
                      // extends behind the app bar for a background image.
                      return Padding(
                        padding: useManualTopPadding
                            ? EdgeInsets.only(
                                top: kToolbarHeight +
                                    MediaQuery.of(context).padding.top,
                              )
                            : EdgeInsets.zero,
                        child: ConnectivityWrapper(
                          child: useManualTopPadding
                              ? MediaQuery.removePadding(
                                  context: context,
                                  removeTop: true,
                                  child: wrapped,
                                )
                              : wrapped,
                        ),
                      );
                    }),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  List<Widget>? _appBarActions(
    BuildContext context,
    NavigationElement activeTab, {
    required bool isAuthenticated,
  }) {
    if (activeTab == NavigationElement.achievements) {
      return [
        DemoLocked(
          child: IconButton.filled(
            icon: const Icon(Icons.qr_code_scanner),
            style: IconButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
            ),
            tooltip: 'QR-Code scannen',
            onPressed: () => openScannerOrLogin(context, ref),
          ),
        ).withPaddingRight(16),
      ];
    }
    if (activeTab != NavigationElement.profile) return null;
    return [
      IconButton(
        icon: Icon(
          Icons.settings,
          color: Theme.of(context).colorScheme.onPrimary,
        ),
        style: IconButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.primary,
        ),
        tooltip: 'Einstellungen',
        onPressed: () {
          context.router.push(const ProfileSettingsRoute());
        },
      ).withPaddingRight(16),
    ];
  }
}
