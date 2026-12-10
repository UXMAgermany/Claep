import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:claep/features/auth/controllers/auth_provider.dart';
import 'package:claep/features/events/controllers/events_controller.dart';
import 'package:claep/features/events/data/demo_events.dart';
import 'package:claep/features/events/models/event_model.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';
import 'package:claep/main.dart';
import 'package:claep/shared/services/api_client.dart';

final eventsControllerProvider = Provider<EventsController>((ref) {
  final client = ref.watch(strapiClientProvider);
  final prefs = ref.watch(sharedPreferenceProviderGlobal);
  return EventsController(client, prefs);
});

/// Events of the demo guest (`assets/demo/events.json`); empty for everyone
/// else.
final demoEventsProvider = FutureProvider<DemoEvents>((ref) async {
  if (!ref.watch(demoGuestProvider)) return kNoDemoEvents;
  final source = await rootBundle.loadString(kDemoEventsAsset);
  return parseDemoEvents(source, now: DateTime.now());
});

/// User id whose participation the event views show: the logged-in user's,
/// or the demo guest's stand-in. Display only — toggles use the real user.
final participationViewerIdProvider = Provider<String?>((ref) {
  final user = ref.watch(authProvider).user;
  if (user != null) return user.id.toString();
  return ref.watch(demoGuestProvider) ? '$kDemoGuestUserId' : null;
});

/// Ids of the events shown as bookmarked: the logged-in user's, or the demo
/// guest's from the demo data. Display only — toggles use the real user.
final bookmarkedEventIdsProvider = Provider<Set<int>>((ref) {
  final user = ref.watch(authProvider).user;
  if (user != null) return user.savedEvents.toSet();
  return ref.watch(demoEventsProvider).value?.savedEventIds ?? const {};
});

/// Two-phase pagination: future events (`startTime >= now`, asc) first, then —
/// once exhausted — past events (`startTime < now`, desc). Guarantees "future
/// first, past last" regardless of how many past events the CMS holds.
class EventsListNotifier extends StateNotifier<AsyncValue<List<EventEntry>>> {
  EventsListNotifier(
    this.controller, {
    Set<EventCategory>? initialCategories,
    required this.useUserAuth,
  })  : _activeFilters = initialCategories ?? {},
        super(const AsyncValue.loading()) {
    fetchInitial();
  }

  final EventsController controller;

  /// Pinned to the auth state — Riverpod rebuilds the notifier on
  /// login/logout, so no setter is needed.
  final bool useUserAuth;
  Set<EventCategory> _activeFilters;
  String? _activeGroupDocumentId;

  static const int _pageSize = 10;

  int _futurePage = 1;
  int _pastPage = 1;
  bool _futureHasMore = true;
  bool _pastHasMore = true;
  bool _isLoadingMore = false;

  bool get hasMore => _futureHasMore || _pastHasMore;
  bool get isLoadingMore => _isLoadingMore;

  Future<List<EventEntry>> _fetch(EventTimeFilter timeFilter, int page) {
    return controller.fetchEvents(
      categories: _activeFilters.isNotEmpty ? _activeFilters : null,
      pageSize: _pageSize,
      page: page,
      timeFilter: timeFilter,
      groupDocumentId: _activeGroupDocumentId,
      useUserAuth: useUserAuth,
    );
  }

  Future<void> fetchInitial({bool silent = true}) async {
    if (state is! AsyncData<List<EventEntry>>) {
      // Cache-first cold start. The cache only holds the unfiltered future
      // feed, so a group or category filter has no matching cache.
      final cached = (_activeGroupDocumentId == null && _activeFilters.isEmpty)
          ? controller.readCachedEvents()
          : null;
      if (cached != null && cached.isNotEmpty) {
        state = AsyncValue.data(cached);
      } else {
        state = const AsyncValue.loading();
      }
    }
    // On refresh keep the existing list visible while fetching.

    try {
      final futureItems = await _fetch(EventTimeFilter.future, 1);
      if (!mounted) return;
      // Commit the cursor reset only on success: a failed refresh keeps the
      // multi-page list, so the cursors must stay in sync or the next loadMore
      // re-appends an already-loaded page.
      _futurePage = 1;
      _pastPage = 1;
      _futureHasMore = futureItems.length == _pageSize;
      _pastHasMore = true;

      List<EventEntry> pastItems = const [];
      if (!_futureHasMore) {
        pastItems = await _fetch(EventTimeFilter.past, 1);
        if (!mounted) return;
        _pastHasMore = pastItems.length == _pageSize;
      }

      state = AsyncValue.data([...futureItems, ...pastItems]);
    } catch (e, stack) {
      if (!mounted) return;
      final keep = state.asData?.value;
      if (keep != null) {
        // Keep the visible list; only surface the error on explicit refresh.
        state = AsyncValue.data(keep);
        if (!silent) rethrow;
        return;
      }
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> loadMore() async {
    if (_isLoadingMore) return;
    if (!_futureHasMore && !_pastHasMore) return;

    final currentState = state;
    if (currentState is! AsyncData<List<EventEntry>>) return;

    _isLoadingMore = true;
    try {
      List<EventEntry> newItems;
      if (_futureHasMore) {
        _futurePage++;
        newItems = await _fetch(EventTimeFilter.future, _futurePage);
        if (!mounted) return;
        _futureHasMore = newItems.length == _pageSize;
      } else {
        _pastPage++;
        newItems = await _fetch(EventTimeFilter.past, _pastPage);
        if (!mounted) return;
        _pastHasMore = newItems.length == _pageSize;
      }

      // Server delivers each phase correctly sorted, so just append.
      final updated = [...currentState.value, ...newItems];
      state = AsyncValue.data(updated);
    } catch (_) {
      // Roll back the cursor so a later scroll retries the same page.
      if (_futureHasMore) {
        _futurePage--;
      } else {
        _pastPage--;
      }
      if (!mounted) return;
      // Keep the visible list on failure; an error state would wipe the cache.
      state = AsyncValue.data(currentState.value);
    } finally {
      _isLoadingMore = false;
    }
  }

  Future<void> fetchEvents({Set<EventCategory>? categories}) async {
    _activeFilters = categories ?? {};
    return fetchInitial();
  }

  /// Only affects the „Alle" tab of the events overview — „Gemerkt"/„Zugesagt"
  /// assemble the list differently.
  Future<void> setGroupFilter({String? groupDocumentId}) async {
    _activeGroupDocumentId = groupDocumentId;
    return fetchInitial();
  }

  Future<void> refresh() async {
    return fetchInitial();
  }

  void updateEventInList(EventEntry updatedEvent) {
    final currentState = state;
    if (currentState is! AsyncData<List<EventEntry>>) return;
    final updatedList = currentState.value.map((event) {
      return event.documentId == updatedEvent.documentId ? updatedEvent : event;
    }).toList();
    state = AsyncValue.data(updatedList);
  }

  void incrementViewCount(String documentId) {
    state.whenData((eventsList) {
      final index = eventsList.indexWhere((e) => e.documentId == documentId);
      if (index == -1) return;
      final current = eventsList[index];
      final newList = List<EventEntry>.from(eventsList);
      newList[index] = current.copyWith(viewCount: current.viewCount + 1);
      state = AsyncValue.data(newList);
    });
  }
}

final eventsListProvider =
    StateNotifierProvider<EventsListNotifier, AsyncValue<List<EventEntry>>>((
  ref,
) {
  final controller = ref.watch(eventsControllerProvider);
  return EventsListNotifier(
    controller,
    // Watch only `isAuthenticated`, not the whole AuthState: bookmarking
    // rebuilds the user object, which would otherwise recreate this notifier
    // and reload the list (losing scroll position) on every toggle.
    useUserAuth: ref.watch(authProvider.select((s) => s.isAuthenticated)),
  );
});

final eventsListByCategoryProvider = StateNotifierProvider.family<
    EventsListNotifier,
    AsyncValue<List<EventEntry>>,
    Set<EventCategory>?>((ref, categories) {
  final controller = ref.watch(eventsControllerProvider);
  return EventsListNotifier(
    controller,
    initialCategories: categories,
    useUserAuth: ref.watch(authProvider.select((s) => s.isAuthenticated)),
  );
});

/// The logged-in user's saved events for „Gemerkt", fetched by id so saved
/// events outside the paginated feed still show up. Empty for everyone else;
/// the demo guest's saved events come from [demoEventsProvider].
final savedEventsProvider = FutureProvider<List<EventEntry>>((ref) async {
  final controller = ref.watch(eventsControllerProvider);
  final savedIds = ref.watch(
    authProvider.select((s) => s.user?.savedEvents ?? const <int>[]),
  );
  return controller.fetchEventsByIds(savedIds, useUserAuth: true);
});

/// The logged-in user's events for „Zugesagt", fetched from the CMS so
/// participations outside the paginated feed still show up. Participations
/// are not part of the user object, so callers invalidate this after a
/// toggle. Empty for everyone else; the demo guest's come from
/// [demoEventsProvider].
final participatingEventsProvider =
    FutureProvider<List<EventEntry>>((ref) async {
  final controller = ref.watch(eventsControllerProvider);
  final userId = ref.watch(authProvider.select((s) => s.user?.id));
  if (userId == null) return const [];
  return controller.fetchParticipatingEvents(userId);
});

final eventDetailProvider =
    FutureProvider.autoDispose.family<EventEntry, String>((
  ref,
  documentId,
) async {
  final controller = ref.watch(eventsControllerProvider);
  final useUserAuth = ref.watch(authProvider.select((s) => s.isAuthenticated));
  return await controller.fetchEventById(documentId, useUserAuth: useUserAuth);
});

/// The event the detail page shows, and whether its comments are still
/// loading. The list entry carries no comments. The newest source wins: the
/// result of the last action, then the event [loaded] on open (null when it
/// isn't fetched, e.g. a demo event). On an error, also while retrying, it
/// falls back to the list entry.
({EventEntry event, bool isLoadingDetails}) resolveDetailEvent({
  required EventEntry listEntry,
  required EventEntry? actionResult,
  required AsyncValue<EventEntry>? loaded,
}) {
  if (actionResult != null) {
    return (event: actionResult, isLoadingDetails: false);
  }
  return (
    event: loaded?.value ?? listEntry,
    isLoadingDetails: loaded != null && !loaded.hasValue && !loaded.hasError,
  );
}

/// Holds no own initial load; the event is already known from the list/detail.
/// Callers pass `isCurrentlyParticipating` explicitly, so the toggle doesn't
/// depend on an internal `state.value` that could be null before an error refetch.
class EventParticipationNotifier
    extends StateNotifier<AsyncValue<EventEntry?>> {
  EventParticipationNotifier(this.controller, this.eventId)
      : super(const AsyncValue.data(null));

  final EventsController controller;
  final String eventId;

  Future<void> toggleParticipation({
    required String userId,
    required bool isCurrentlyParticipating,
  }) async {
    state = const AsyncValue.loading();
    try {
      final updated = isCurrentlyParticipating
          ? await controller.removeParticipant(eventId, userId)
          : await controller.addParticipant(eventId, userId);
      state = AsyncValue.data(updated);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  void updateEvent(EventEntry updatedEvent) {
    state = AsyncValue.data(updatedEvent);
  }
}

final eventParticipationProvider = StateNotifierProvider.family<
    EventParticipationNotifier,
    AsyncValue<EventEntry?>,
    String>((ref, eventId) {
  final controller = ref.watch(eventsControllerProvider);
  return EventParticipationNotifier(controller, eventId);
});
