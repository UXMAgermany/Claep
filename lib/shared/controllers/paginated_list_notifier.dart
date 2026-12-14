import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

/// Base for paginated-list StateNotifiers; subclasses implement [fetchPage].
abstract class PaginatedListNotifier<T>
    extends StateNotifier<AsyncValue<List<T>>> {
  PaginatedListNotifier({required this.pageSize})
      : super(const AsyncValue.loading());

  final int pageSize;
  int _currentPage = 1;
  bool _hasMore = true;
  bool _isLoadingMore = false;

  bool get hasMore => _hasMore;
  bool get isLoadingMore => _isLoadingMore;

  Future<List<T>> fetchPage(int page);

  /// Override to apply custom sorting after items are fetched or combined.
  void sortItems(List<T> items) {}

  /// Cache fallback for the cache-first cold start (default none). Subclasses
  /// return the persisted default feed only when no filter is active, else the
  /// filtered view would be overwritten.
  List<T>? readCache() => null;

  /// [silent] true (cold start / filter change) never throws. [silent] false
  /// (pull-to-refresh) rethrows on error when a list exists, so the overview
  /// can surface the offline banner while keeping the list.
  Future<void> fetchInitial({bool silent = true}) async {
    final hasData = state is AsyncData<List<T>>;
    if (!hasData) {
      final cached = readCache();
      if (cached != null && cached.isNotEmpty) {
        sortItems(cached);
        state = AsyncValue.data(cached);
      } else {
        state = const AsyncValue.loading();
      }
    }
    // On refresh or cache-first the list stays visible during the fetch.

    try {
      final items = await fetchPage(1);
      if (!mounted) return;
      // Commit the cursor reset only on success: a failed refresh keeps the
      // multi-page list, so the cursor must stay in sync or the next loadMore
      // re-appends an already-loaded page.
      _currentPage = 1;
      _hasMore = items.length == pageSize;
      sortItems(items);
      state = AsyncValue.data(items);
    } catch (e, stack) {
      if (!mounted) return;
      final keep = state.asData?.value;
      if (keep != null) {
        state = AsyncValue.data(keep);
        if (!silent) {
          rethrow;
        }
        return;
      }
      state = AsyncValue.error(e, stack);
    }
  }

  /// Load the next page and append to the current list.
  Future<void> loadMore() async {
    if (_isLoadingMore || !_hasMore) return;

    final currentState = state;
    if (currentState is! AsyncData<List<T>>) return;

    _isLoadingMore = true;
    _currentPage++;

    try {
      final newItems = await fetchPage(_currentPage);
      if (!mounted) return;
      _hasMore = newItems.length == pageSize;

      final updatedList = [...currentState.value, ...newItems];
      sortItems(updatedList);
      state = AsyncValue.data(updatedList);
    } catch (_) {
      _currentPage--;
      if (!mounted) return;
      // Keep the current list visible on failure (offline / next-page error);
      // an error state would wipe the cached list. The cursor is rolled back
      // above so a later scroll retries the same page.
      state = AsyncValue.data(currentState.value);
    } finally {
      _isLoadingMore = false;
    }
  }

  /// Silent programmatic reload (create flow, notification refresh). Pull-to-
  /// refresh uses `fetchInitial(silent: false)` to surface errors instead.
  Future<void> refresh() => fetchInitial();

  void updateItemInList(bool Function(T item) matcher, T updatedItem) {
    final currentState = state;
    if (currentState is AsyncData<List<T>>) {
      final updatedList = currentState.value.map((item) {
        return matcher(item) ? updatedItem : item;
      }).toList();
      state = AsyncValue.data(updatedList);
    }
  }
}
