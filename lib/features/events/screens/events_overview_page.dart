import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/features/auth/controllers/auth_provider.dart';
import 'package:claep/features/events/controllers/events_filter_provider.dart';
import 'package:claep/features/events/controllers/events_provider.dart';
import 'package:claep/features/events/data/demo_events.dart';
import 'package:claep/features/events/models/event_model.dart';
import 'package:claep/router/controllers/app_router.gr.dart';
import 'package:claep/router/models/navigation_entry.dart';
import 'package:claep/router/screens/main_page.dart';
import 'package:claep/shared/controllers/connectivity_provider.dart';
import 'package:claep/shared/controllers/group_filter_provider.dart';
import 'package:claep/shared/controllers/scroll_controller_provider.dart';
import 'package:claep/shared/controllers/seen_posts_provider.dart';
import 'package:claep/shared/extensions/padding_extension.dart';
import 'package:claep/shared/utils/badge_helper.dart';
import 'package:claep/shared/utils/unseen_sort_helper.dart';
import 'package:claep/shared/widgets/category_dropdown.dart';
import 'package:claep/shared/widgets/connection_error_widget.dart';
import 'package:claep/shared/widgets/empty_state.dart';
import 'package:claep/shared/widgets/event_card_wrapper.dart';
import 'package:claep/features/tenant/controllers/tenant_features_provider.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/shared/widgets/group_dropdown.dart';
import 'package:claep/shared/widgets/text.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';

@RoutePage()
class EventsOverviewPage extends ConsumerStatefulWidget {
  const EventsOverviewPage({super.key});

  @override
  ConsumerState<EventsOverviewPage> createState() => _EventsOverviewPageState();
}

class _EventsOverviewPageState extends ConsumerState<EventsOverviewPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ScrollController _alleScrollController = ScrollController();
  final ScrollController _gemerktScrollController = ScrollController();
  final ScrollController _zugesagtScrollController = ScrollController();
  bool _isRegistered = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        ref.read(seenPostsProvider.notifier).flushPending();
        _updateRegisteredScrollController();
      }
    });

    _alleScrollController.addListener(_onAlleScroll);

    // Register the first tab's controller as the default.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(scrollControllerProvider.notifier).registerController(
              tabIndexOf(NavigationElement.events),
              _alleScrollController,
            );
        _isRegistered = true;

        final initialFilters = ref.read(eventsFilterProvider);
        ref.read(eventsListProvider.notifier).fetchEvents(
              categories: initialFilters.isNotEmpty ? initialFilters : null,
            );
      }
    });
  }

  ScrollController get _activeScrollController {
    switch (_tabController.index) {
      case 1:
        return _gemerktScrollController;
      case 2:
        return _zugesagtScrollController;
      default:
        return _alleScrollController;
    }
  }

  void _updateRegisteredScrollController() {
    if (!_isRegistered) return;
    try {
      ref.read(scrollControllerProvider.notifier).registerController(
            tabIndexOf(NavigationElement.events),
            _activeScrollController,
          );
    } catch (_) {
      // Widget disposed, skip registration
    }
  }

  @override
  void dispose() {
    if (_isRegistered) {
      try {
        ref.read(scrollControllerProvider.notifier).unregisterController(
              tabIndexOf(NavigationElement.events),
              _activeScrollController,
            );
      } catch (_) {
        // Widget already disposed, skip unregistration
      }
    }
    _alleScrollController.dispose();
    _gemerktScrollController.dispose();
    _zugesagtScrollController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _onAlleScroll() {
    if (_alleScrollController.position.pixels >=
        _alleScrollController.position.maxScrollExtent * 0.9) {
      ref.read(eventsListProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final selectedEventsFilters = ref.watch(eventsFilterProvider);
    final eventsAsyncValue = ref.watch(eventsListProvider);
    final savedEventsAsync = ref.watch(savedEventsProvider);
    final participatingEventsAsync = ref.watch(participatingEventsProvider);
    final currentUser = authState.user;
    final isDemoGuest = ref.watch(demoGuestProvider);
    final bookmarkedEventIds = ref.watch(bookmarkedEventIdsProvider);
    final participationViewerId = ref.watch(participationViewerIdProvider);
    final demoEvents = filterDemoEvents(
      ref.watch(demoEventsProvider).value?.events ?? const [],
      categories: selectedEventsFilters,
      groupDocumentId:
          ref.watch(tenantFeaturesProvider).isEnabled(TenantFeature.groups)
              ? ref.watch(groupFilterProvider('events'))
              : null,
    );

    ref.listen<Set<EventCategory>>(eventsFilterProvider, (previous, next) {
      ref
          .read(eventsListProvider.notifier)
          .fetchEvents(categories: next.isNotEmpty ? next : null);
    });

    // Group filter refetches the „Alle" feed; „Gemerkt"/„Zugesagt" load their
    // own lists and ignore it.
    ref.listen<String?>(groupFilterProvider('events'), (previous, next) {
      if (previous == next) return;
      if (!ref.read(tenantFeaturesProvider).isEnabled(TenantFeature.groups)) {
        return;
      }
      ref.read(eventsListProvider.notifier).setGroupFilter(
            groupDocumentId: next,
          );
    });

    if (!ref.watch(showsMemberViewProvider)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.router.replaceAll([const EventsLoggedOutRoute()]);
        }
      });
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Alle'),
            Tab(text: 'Gemerkt'),
            Tab(text: 'Zugesagt'),
          ],
        ),
        Expanded(
          child: eventsAsyncValue.when(
            data: (cmsEvents) {
              final events = [...cmsEvents, ...demoEvents];
              return TabBarView(
                controller: _tabController,
                children: [
                  _buildEventsList(
                    context,
                    events,
                    currentUser,
                    selectedEventsFilters,
                    _alleScrollController,
                    showPopular: true,
                    showGroupFilter: true,
                  ),
                  // Saved events are fetched by id, not filtered from the
                  // paginated feed, so saved events outside the loaded window
                  // still appear. Only the visible category filter applies.
                  // Keeps the previous list while re-fetching after a toggle.
                  savedEventsAsync.when(
                    skipLoadingOnReload: true,
                    data: (savedEvents) => _buildEventsList(
                      context,
                      [
                        ...savedEvents,
                        ...demoEvents.where(
                          (event) => bookmarkedEventIds.contains(event.id),
                        ),
                      ]
                          .where(
                            (event) =>
                                selectedEventsFilters.isEmpty ||
                                selectedEventsFilters.contains(event.category),
                          )
                          .toList(),
                      currentUser,
                      selectedEventsFilters,
                      _gemerktScrollController,
                      emptyMessage: isDemoGuest
                          ? 'In der Demo kannst du keine Events merken. Hier findest du später deine gemerkten Events.'
                          : "Du hast dir noch keine Events gemerkt. Klick auf das Lesezeichen-Icon bei Events, um sie hier zu sehen.",
                    ),
                    loading: () => const SizedBox(
                      height: 300,
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (error, stack) => SizedBox(
                      height: 300,
                      child: Center(
                        child: ConnectionErrorWidget(
                          errorMessage: error.toString(),
                          onRetry: () => ref.invalidate(savedEventsProvider),
                          height: 300,
                        ),
                      ),
                    ),
                  ),
                  // Like „Gemerkt": fetched from the CMS, not filtered from
                  // the paginated feed; only the category filter applies.
                  participatingEventsAsync.when(
                    skipLoadingOnReload: true,
                    data: (participatingEvents) => _buildEventsList(
                      context,
                      [
                        ...participatingEvents,
                        ...demoEvents.where(
                          (event) =>
                              participationViewerId != null &&
                              event.isUserParticipating(participationViewerId),
                        ),
                      ]
                          .where(
                            (event) =>
                                selectedEventsFilters.isEmpty ||
                                selectedEventsFilters.contains(event.category),
                          )
                          .toList(),
                      currentUser,
                      selectedEventsFilters,
                      _zugesagtScrollController,
                      emptyMessage: isDemoGuest
                          ? 'In der Demo kannst du keinen Events zusagen. Hier findest du später deine Zusagen.'
                          : 'Du hast noch zu keinem Event zugesagt. Klick bei einem Event auf den Button „Jäp, bin dabei", um es hier zu sehen.',
                    ),
                    loading: () => const SizedBox(
                      height: 300,
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (error, stack) => SizedBox(
                      height: 300,
                      child: Center(
                        child: ConnectionErrorWidget(
                          errorMessage: error.toString(),
                          onRetry: () =>
                              ref.invalidate(participatingEventsProvider),
                          height: 300,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
            loading: () => const SizedBox(
              height: 300,
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, stack) => SizedBox(
              height: 300,
              child: Center(
                child: ConnectionErrorWidget(
                  errorMessage: error.toString(),
                  onRetry: () =>
                      ref.read(eventsListProvider.notifier).refresh(),
                  height: 300,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEventsList(
    BuildContext context,
    List<EventEntry> allEvents,
    dynamic currentUser,
    Set<EventCategory> selectedEventsFilters,
    ScrollController scrollController, {
    bool showPopular = false,
    bool showGroupFilter = false,
    String? emptyMessage,
  }) {
    final seenPosts = ref.watch(seenPostsProvider);
    // Callers pass the events already filtered.
    final filteredEvents = sortWithBadges(
      allEvents,
      seenPosts,
      (e) => e.documentId,
      (e) => e.isPast,
      compare: _eventOrder,
    );

    // Pre-sort by participant count DESC is preserved within the „neu"/
    // „gesehen" groups; `sortWithBadges` pushes past events to the end.
    final popularEvents = showPopular
        ? allEvents.where((event) => event.participantCount >= 10)
        : <EventEntry>[];
    final topPopular = sortWithBadges(
      popularEvents.toList()
        ..sort((a, b) => b.participantCount.compareTo(a.participantCount)),
      seenPosts,
      (e) => e.documentId,
      (e) => e.isPast,
    );

    return RefreshIndicator(
      onRefresh: () async {
        ref.read(seenPostsProvider.notifier).flushPending();
        ref.invalidate(savedEventsProvider);
        ref.invalidate(participatingEventsProvider);
        await runRefresh(
          ref,
          () =>
              ref.read(eventsListProvider.notifier).fetchInitial(silent: false),
        );
      },
      child: ListView(
        controller: scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        scrollCacheExtent: const ScrollCacheExtent.pixels(100),
        children: [
          const SizedBox(height: 16),

          if (showPopular && topPopular.isNotEmpty) ...[
            Semantics(
              header: true,
              child: HeadlineSmallEmphasized(text: "Beliebt"),
            ).withPaddingX(16),
            const SizedBox(height: 12),
            // 424 fits the tallest compact card: one-line title, subtitle
            // and the group line.
            SizedBox(
              height: 424,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollCacheExtent: const ScrollCacheExtent.pixels(50),
                itemCount: topPopular.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final event = topPopular[index];
                  return VisibilityDetector(
                    key: Key('event_popular_${event.documentId}'),
                    onVisibilityChanged: (info) {
                      if (info.visibleFraction > 0.5) {
                        ref
                            .read(seenPostsProvider.notifier)
                            .markAsSeen(event.documentId);
                      }
                    },
                    child: EventCardWrapper(
                      event: event,
                      isFullWidth: false,
                      isNew: !event.isPast &&
                          isNewPost(
                            documentId: event.documentId,
                            createdAt: event.createdAt,
                            seenPosts: seenPosts,
                            isLoaded:
                                ref.read(seenPostsProvider.notifier).isLoaded,
                            firstLoginAt: ref
                                .read(seenPostsProvider.notifier)
                                .firstLoginAt,
                          ),
                      onTap: () => context.router.push(
                        EventDetailRoute(eventEntry: event),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            if (filteredEvents.isNotEmpty)
              Semantics(
                header: true,
                child: HeadlineSmallEmphasized(text: "Alle"),
              ).withPadding(16, 0, 8, 12),
          ],

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              spacing: 8,
              children: [
                Flexible(
                  child: CategoryDropdown<EventCategory>(
                    categories: const [
                      EventCategory.sport,
                      EventCategory.music,
                      EventCategory.food,
                      EventCategory.gaming,
                      EventCategory.diy,
                      EventCategory.other,
                    ],
                    selectedCategories: selectedEventsFilters,
                    labelBuilder: (c) => c.getDisplayName(),
                    onToggle: (category) => ref
                        .read(eventsFilterProvider.notifier)
                        .toggle(category),
                  ),
                ),
                if (showGroupFilter)
                  const Flexible(child: GroupDropdown(featureKey: 'events')),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (filteredEvents.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                child: EmptyState(
                  title: "Ganz schön leer hier!",
                  message: selectedEventsFilters.isEmpty
                      ? (emptyMessage ??
                          "Hier ist noch nichts los. Schau später nochmal rein, um die neuesten Beiträge und Infos zu sehen!")
                      : "Für die ausgewählten Filter gibt es keine Events. Probiere andere Filter aus!",
                ),
              ),
            )
          else
            ...filteredEvents.map((event) {
              return VisibilityDetector(
                key: Key('event_${event.documentId}'),
                onVisibilityChanged: (info) {
                  if (info.visibleFraction > 0.5) {
                    ref
                        .read(seenPostsProvider.notifier)
                        .markAsSeen(event.documentId);
                  }
                },
                child: EventCardWrapper(
                  event: event,
                  isNew: !event.isPast &&
                      isNewPost(
                        documentId: event.documentId,
                        createdAt: event.createdAt,
                        seenPosts: seenPosts,
                        isLoaded: ref.read(seenPostsProvider.notifier).isLoaded,
                        firstLoginAt:
                            ref.read(seenPostsProvider.notifier).firstLoginAt,
                      ),
                  padding: const EdgeInsets.only(
                    left: 16,
                    right: 16,
                    bottom: 16,
                  ),
                  onTap: () =>
                      context.router.push(EventDetailRoute(eventEntry: event)),
                ),
              );
            }),

          if (filteredEvents.isNotEmpty) const SizedBox(height: 32),
        ],
      ),
    );
  }
}

/// Sort within each `sortWithBadges` group: „vorbei" DESC (recent past first),
/// „neu"/„gesehen" ASC (next event first), so past events reliably end up last.
int _eventOrder(EventEntry a, EventEntry b) {
  if (a.isPast && b.isPast) {
    return b.startTime.compareTo(a.startTime);
  }
  return a.startTime.compareTo(b.startTime);
}
