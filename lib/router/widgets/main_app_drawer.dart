import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/features/achievements/controllers/scan_launcher.dart';
import 'package:claep/features/auth/controllers/auth_provider.dart';
import 'package:claep/features/events/controllers/events_provider.dart';
import 'package:claep/features/events/models/event_model.dart';
import 'package:claep/features/groups/controllers/groups_provider.dart';
import 'package:claep/features/groups/models/group_model.dart';
import 'package:claep/features/news/controllers/news_provider.dart';
import 'package:claep/features/news/models/news_model.dart';
import 'package:claep/features/shorts/controllers/shorts_provider.dart';
import 'package:claep/features/shorts/models/shorts_model.dart';
import 'package:claep/features/surveys/controllers/surveys_provider.dart';
import 'package:claep/features/surveys/models/survey_model.dart';
import 'package:claep/features/tenant/controllers/tenant_features_provider.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/router/controllers/app_router.gr.dart';
import 'package:claep/router/models/navigation_entry.dart';
import 'package:claep/router/screens/main_page.dart';
import 'package:claep/shared/controllers/scroll_controller_provider.dart';
import 'package:claep/shared/controllers/seen_posts_provider.dart';
import 'package:claep/shared/utils/badge_helper.dart';
import 'package:claep/shared/widgets/text.dart';

class MainAppDrawer extends ConsumerWidget {
  const MainAppDrawer({super.key});

  bool _hasNewPosts<T>(
    AsyncValue<List<T>> asyncList,
    Set<String> seenPosts,
    bool isLoaded,
    DateTime? firstLoginAt,
    String Function(T) getId,
    DateTime Function(T) getCreatedAt,
  ) {
    return asyncList.whenOrNull(
          data: (items) => items.any((item) => isNewPost(
                documentId: getId(item),
                createdAt: getCreatedAt(item),
                seenPosts: seenPosts,
                isLoaded: isLoaded,
                firstLoginAt: firstLoginAt,
              )),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tabs = AutoTabsRouter.of(context);

    final features = ref.watch(tenantFeaturesProvider);
    final newsOn = features.isEnabled(TenantFeature.news);
    final shortsOn = features.isEnabled(TenantFeature.shorts);
    final eventsOn = features.isEnabled(TenantFeature.events);
    final surveysOn = features.isEnabled(TenantFeature.surveys);
    final groupsOn = features.isEnabled(TenantFeature.groups);

    final authState = ref.watch(authProvider);
    final isAuthenticated = authState.isAuthenticated;
    final userDocumentId = authState.user?.documentId;
    final persistedPosts = ref.watch(persistedPostsProvider);
    // Only watch lists of areas the Gemeinde uses — watching starts loading.
    final newsAsync = newsOn
        ? ref.watch(newsListProvider)
        : const AsyncData(<NewsEntry>[]);
    final shortsAsync = shortsOn
        ? ref.watch(shortsListProvider)
        : const AsyncData(<ShortsEntry>[]);
    final eventsAsync = eventsOn
        ? ref.watch(eventsListProvider)
        : const AsyncData(<EventEntry>[]);
    final surveysAsync = surveysOn
        ? ref.watch(surveysListProvider)
        : const AsyncData(<SurveyEntry>[]);
    final myGroupsAsync = groupsOn
        ? ref.watch(myGroupsProvider)
        : const AsyncData(<Group>[]);

    // Rebuild hook: without this watch the drawer isn't rebuilt when
    // markFirstLoginIfNeeded emits.
    ref.watch(seenPostsProvider);
    final seenNotifier = ref.read(seenPostsProvider.notifier);
    final isLoaded = seenNotifier.isLoaded;
    final firstLoginAt = seenNotifier.firstLoginAt;

    final hasUnseenNews = isAuthenticated &&
        (_hasNewPosts(newsAsync, persistedPosts, isLoaded, firstLoginAt,
                (e) => e.documentId, (e) => e.createdAt) ||
            _hasNewPosts(shortsAsync, persistedPosts, isLoaded, firstLoginAt,
                (e) => e.documentId, (e) => e.createdAt));
    final hasUnseenEvents = isAuthenticated &&
        _hasNewPosts(
          eventsAsync
              .whenData((events) => events.where((e) => !e.isPast).toList()),
          persistedPosts,
          isLoaded,
          firstLoginAt,
          (e) => e.documentId,
          (e) => e.createdAt,
        );
    final hasUnseenSurveys = isAuthenticated &&
        _hasNewPosts(
          surveysAsync.whenData((surveys) => surveys
              .where((s) =>
                  s.getStatus(null) != SurveyStatus.expired &&
                  s.getStatus(null) != SurveyStatus.completed)
              .toList()),
          persistedPosts,
          isLoaded,
          firstLoginAt,
          (e) => e.documentId,
          (e) => e.createdAt,
        );
    // Red dot on the groups item for admins with open join requests. Check
    // isAdmin explicitly — a non-admin's own open request would else self-match.
    final hasPendingGroupRequests = isAuthenticated &&
        userDocumentId != null &&
        (myGroupsAsync.whenOrNull(
              data: (groups) => groups.any((g) =>
                  g.isAdmin(userDocumentId) && g.pendingRequests.isNotEmpty),
            ) ??
            false);

    final topInset = MediaQuery.of(context).padding.top;
    return Theme(
      data: Theme.of(context).copyWith(
        drawerTheme: Theme.of(context).drawerTheme.copyWith(width: 210),
      ),
      // Strip the top inset so the drawer extends behind the status bar/notch;
      // the close button adds it back so it stays tappable below the cutout.
      child: MediaQuery.removePadding(
        context: context,
        removeTop: true,
        child: NavigationDrawer(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20, 16 + topInset, 20, 4),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: IconButton(
                  icon: const Icon(Icons.menu_open),
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                ),
              ),
            ),
            _DrawerContextualFab(activeIndex: tabs.activeIndex),
            const SizedBox(height: 40),
            ...firstLevelDestinations.asMap().entries
                .where((entry) => isDestinationVisible(entry.value, features))
                .map((entry) {
              final index = entry.key;
              final element = entry.value;
              final isActive = tabs.activeIndex == index;
              final showDot = switch (element) {
                NavigationElement.news => hasUnseenNews,
                NavigationElement.events => hasUnseenEvents,
                NavigationElement.surveys => hasUnseenSurveys,
                NavigationElement.groups => hasPendingGroupRequests,
                _ => false,
              };
              return _DrawerNavItem(
                element: element,
                isActive: isActive,
                showDot: showDot,
                onTap: () {
                  Navigator.of(context).pop();
                  _onTabSelected(ref, tabs, index);
                },
              );
            }),
          ],
        ),
      ),
    );
  }
}

void _onTabSelected(WidgetRef ref, TabsRouter tabsRouter, int index) {
  if (index == tabsRouter.activeIndex) {
    final stackRouter = tabsRouter.stackRouterOfIndex(index);
    if (stackRouter != null && stackRouter.canPop()) {
      try {
        stackRouter.maybePop();
      } catch (_) {
        // Stack already popped (race).
      }
    } else {
      ref.read(scrollControllerProvider.notifier).scrollToTop(index);
    }
  } else {
    switchToTab(ref, tabsRouter, index);
  }
}

/// Tab-contextual "+ News"/"+ Gruppe"/… action below the drawer's close button.
/// Gruppen is the first user-facing creation flow (any authenticated non-admin),
/// while News/Events/Umfragen stay JUP-Admin only.
class _DrawerContextualFab extends ConsumerWidget {
  const _DrawerContextualFab({required this.activeIndex});

  final int activeIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final isCLAEPAdmin = authState.user?.isCLAEPAdmin ?? false;
    final isAuthenticated = authState.isAuthenticated;

    final element = activeIndex >= 0 && activeIndex < firstLevelDestinations.length
        ? firstLevelDestinations[activeIndex]
        : null;

    final action = _actionFor(element, ref);
    if (action == null) return const SizedBox.shrink();

    final canShow = switch (element) {
      // Scan is available to everyone, even logged out (tap shows a login card).
      NavigationElement.achievements => true,
      NavigationElement.groups => isAuthenticated &&
          ref.watch(canUserCreateGroupProvider),
      NavigationElement.news ||
      NavigationElement.events ||
      NavigationElement.surveys =>
          isAuthenticated && ref.watch(canCreateScopedContentProvider),
      _ => isCLAEPAdmin,
    };
    if (!canShow) return const SizedBox.shrink();

    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: FloatingActionButton.extended(
          heroTag: 'drawer_contextual_fab',
          backgroundColor: colors.primaryContainer,
          foregroundColor: colors.onPrimaryContainer,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          icon: Icon(action.icon),
          label:
              TitleMedium(text: action.label, color: colors.onPrimaryContainer),
          onPressed: () {
            Navigator.of(context).pop();
            action.onPressed(context);
          },
        ),
      ),
    );
  }

  _DrawerFabAction? _actionFor(NavigationElement? element, WidgetRef ref) {
    switch (element) {
      case NavigationElement.achievements:
        return _DrawerFabAction(
          label: 'Scannen',
          icon: Icons.qr_code_scanner,
          onPressed: (ctx) => openScannerOrLogin(ctx, ref),
        );
      case NavigationElement.news:
        return _DrawerFabAction(
          label: 'News',
          onPressed: (ctx) => ctx.router.push(const NewsCreateRoute()),
        );
      case NavigationElement.events:
        return _DrawerFabAction(
          label: 'Event',
          onPressed: (ctx) => ctx.router.push(const EventCreateRoute()),
        );
      case NavigationElement.surveys:
        return _DrawerFabAction(
          label: 'Umfrage',
          onPressed: (ctx) => ctx.router.push(const SurveyCreateRoute()),
        );
      case NavigationElement.groups:
        return _DrawerFabAction(
          label: 'Gruppe',
          onPressed: (ctx) => ctx.router.push(const GroupCreateRoute()),
        );
      default:
        return null;
    }
  }
}

class _DrawerFabAction {
  const _DrawerFabAction({
    required this.label,
    required this.onPressed,
    this.icon = Icons.add,
  });
  final String label;
  final IconData icon;
  final void Function(BuildContext context) onPressed;
}

/// Content-width pill nav item (Figma `rounded-[100px]`, gap 8, padding 16),
/// sized to its icon + label rather than full width.
String _dotSemanticsHint(NavigationElement element) {
  switch (element) {
    case NavigationElement.groups:
      return 'neue Beitrittsanfragen';
    default:
      return 'neue Inhalte';
  }
}

class _DrawerNavItem extends StatelessWidget {
  const _DrawerNavItem({
    required this.element,
    required this.isActive,
    required this.showDot,
    required this.onTap,
  });

  final NavigationElement element;
  final bool isActive;
  final bool showDot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final labelColor =
        isActive ? colors.onSecondaryContainer : colors.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Semantics(
          button: true,
          selected: isActive,
          label:
              '${mapNavigationLabel(element)}${showDot ? ', ${_dotSemanticsHint(element)}' : ''}',
          excludeSemantics: true,
          child: Material(
            color: isActive ? colors.secondaryContainer : Colors.transparent,
            borderRadius: BorderRadius.circular(100),
            child: InkWell(
              borderRadius: BorderRadius.circular(100),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Badge(
                      isLabelVisible: showDot,
                      smallSize: 6,
                      backgroundColor: colors.error,
                      child: IconTheme.merge(
                        data: IconThemeData(color: labelColor),
                        child: mapNavigationIcon(element, isActive),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      mapNavigationLabel(element),
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                        height: 20 / 14,
                        letterSpacing: 0.1,
                        color: labelColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
