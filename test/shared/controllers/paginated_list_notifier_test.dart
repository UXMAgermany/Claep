import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/shared/controllers/paginated_list_notifier.dart';

/// Steuerbare Test-Subklasse: [fetchPage] liefert wahlweise [pageResult] oder
/// wirft [throwError]; [readCache] liefert die gesetzte [cache]-Liste.
class _TestNotifier extends PaginatedListNotifier<int> {
  _TestNotifier({super.pageSize = 3});

  List<int>? cache;
  List<int> pageResult = const [];

  /// Per-page results for pagination tests; falls back to [pageResult] when null.
  Map<int, List<int>>? pages;
  final List<int> requestedPages = [];
  Object? throwError;
  int fetchPageCalls = 0;

  /// Wenn gesetzt, sortiert [sortItems] absteigend (verifiziert, dass der
  /// cache-first-Pfad ebenfalls sortiert).
  bool sortDescending = false;

  @override
  List<int>? readCache() => cache;

  @override
  Future<List<int>> fetchPage(int page) async {
    fetchPageCalls++;
    requestedPages.add(page);
    final error = throwError;
    if (error != null) throw error;
    final pages = this.pages;
    if (pages != null) return pages[page] ?? const [];
    return pageResult;
  }

  @override
  void sortItems(List<int> items) {
    if (sortDescending) {
      items.sort((a, b) => b.compareTo(a));
    }
  }
}

/// Sammelt jeden State ab Registrierung (nicht sofort feuernd).
List<AsyncValue<List<int>>> _record(_TestNotifier notifier) {
  final states = <AsyncValue<List<int>>>[];
  notifier.addListener(states.add, fireImmediately: false);
  return states;
}

void main() {
  group('PaginatedListNotifier cache-first', () {
    test('Kaltstart MIT Cache: state ist sofort AsyncData(cached), dann '
        'AsyncData(fresh) ohne sichtbares AsyncLoading', () async {
      final notifier = _TestNotifier()
        ..cache = [1, 2]
        ..pageResult = [10, 20, 30];
      final states = _record(notifier);

      // Synchron vor dem Auflösen des Fetch: sofort die gecachte Liste, kein
      // Loading-Spinner.
      final future = notifier.fetchInitial();
      expect(notifier.state, isA<AsyncData<List<int>>>());
      expect(notifier.state.asData!.value, [1, 2]);

      await future;

      expect(
        states.any((s) => s is AsyncLoading),
        isFalse,
        reason: 'cache-first darf keinen Loading-Zwischenschritt zeigen',
      );
      expect(states.first, isA<AsyncData<List<int>>>());
      expect(states.first.asData!.value, [1, 2]);
      expect(notifier.state, isA<AsyncData<List<int>>>());
      expect(notifier.state.asData!.value, [10, 20, 30]);
    });

    test('Kaltstart OHNE Cache: AsyncLoading dann AsyncData', () async {
      final notifier = _TestNotifier()..pageResult = [10, 20, 30];

      // fetchInitial läuft synchron bis zum ersten await -> state ist hier
      // bereits/noch Loading, bevor der Fetch auflöst.
      final future = notifier.fetchInitial();
      expect(notifier.state, isA<AsyncLoading<List<int>>>());

      await future;
      expect(notifier.state, isA<AsyncData<List<int>>>());
      expect(notifier.state.asData!.value, [10, 20, 30]);
    });

    test('Kaltstart OHNE Cache + fetch wirft: endet als AsyncError', () async {
      final notifier = _TestNotifier()..throwError = Exception('offline');

      await notifier.fetchInitial();

      expect(notifier.state, isA<AsyncError<List<int>>>());
    });

    test('Kaltstart-Hintergrundfehler MIT Cache (silent): data BLEIBT, '
        'wirft NICHT', () async {
      final notifier = _TestNotifier()
        ..cache = [1, 2]
        ..throwError = Exception('offline');

      await notifier.fetchInitial(); // darf nicht werfen

      expect(notifier.state, isA<AsyncData<List<int>>>());
      expect(notifier.state.asData!.value, [1, 2]);
    });

    test('cache-first wendet sortItems auf die gecachte Liste an', () async {
      final notifier = _TestNotifier()
        ..sortDescending = true
        ..cache = [1, 3, 2]
        ..pageResult = [5, 4, 6];
      final states = _record(notifier);

      await notifier.fetchInitial();

      expect(states.first.asData!.value, [3, 2, 1]);
      expect(notifier.state.asData!.value, [6, 5, 4]);
    });
  });

  group('PaginatedListNotifier Refresh-Resilienz', () {
    test('fetchInitial(silent: false) bei Fehler: bestehende Liste BLEIBT und '
        'wirft (Pull-to-Refresh)', () async {
      final notifier = _TestNotifier()..pageResult = [10, 20, 30];
      await notifier.fetchInitial();
      expect(notifier.state.asData!.value, [10, 20, 30]);

      notifier.throwError = Exception('offline');

      await expectLater(
        notifier.fetchInitial(silent: false),
        throwsA(isA<Exception>()),
      );
      expect(notifier.state, isA<AsyncData<List<int>>>());
      expect(notifier.state.asData!.value, [10, 20, 30]);
    });

    test('refresh() bei Fehler mit bestehender Liste: BLEIBT, wirft NICHT '
        '(programmatischer Reload, z.B. Create-Flow)', () async {
      final notifier = _TestNotifier()..pageResult = [10, 20, 30];
      await notifier.fetchInitial();

      notifier.throwError = Exception('offline');

      await notifier.refresh(); // still: darf nicht werfen
      expect(notifier.state, isA<AsyncData<List<int>>>());
      expect(notifier.state.asData!.value, [10, 20, 30]);
    });

    test(
      'refresh() ohne bestehende Liste bei Fehler: AsyncError, kein Wurf',
      () async {
        final notifier = _TestNotifier()..throwError = Exception('offline');

        // Kein vorheriger erfolgreicher Load -> state ist AsyncLoading, keine
        // data zum Behalten -> Fehlerseite, aber (silent-Logik) kein Wurf.
        await notifier.refresh();

        expect(notifier.state, isA<AsyncError<List<int>>>());
      },
    );
  });

  group('PaginatedListNotifier Pagination-Cursor', () {
    test('loadMore bei Fehler: sichtbare Liste BLEIBT (kein AsyncError) und '
        'Cursor wird zurückgerollt -> Retry lädt dieselbe Seite', () async {
      final notifier = _TestNotifier()
        ..pages = {
          1: [1, 2, 3],
          2: [4, 5, 6],
        };
      await notifier.fetchInitial();
      expect(notifier.state.asData!.value, [1, 2, 3]);

      notifier.throwError = Exception('offline');
      await notifier.loadMore();

      // Gecachte/geladene Liste bleibt sichtbar statt Fehlerseite.
      expect(notifier.state, isA<AsyncData<List<int>>>());
      expect(notifier.state.asData!.value, [1, 2, 3]);

      notifier.throwError = null;
      await notifier.loadMore();
      expect(notifier.state.asData!.value, [1, 2, 3, 4, 5, 6]);
      // Der Fehl-Versuch rollte auf Seite 2 zurück, kein Übersprung auf 3.
      expect(notifier.requestedPages, [1, 2, 2]);
    });

    test('fehlgeschlagener Refresh hält mehrseitige Liste UND Cursor synchron: '
        'nächstes loadMore lädt die nächste Seite, kein Duplikat', () async {
      final notifier = _TestNotifier()
        ..pages = {
          1: [1, 2, 3],
          2: [4, 5, 6],
          3: [7, 8, 9],
        };
      await notifier.fetchInitial(); // Seite 1
      await notifier.loadMore(); // Seite 2 -> [1..6], Cursor = 2
      expect(notifier.state.asData!.value, [1, 2, 3, 4, 5, 6]);

      // Pull-to-Refresh schlägt fehl: Liste bleibt, Cursor darf NICHT auf 1
      // zurückfallen (sonst re-appended das nächste loadMore Seite 2).
      notifier.throwError = Exception('offline');
      await expectLater(
        notifier.fetchInitial(silent: false),
        throwsA(isA<Exception>()),
      );
      expect(notifier.state.asData!.value, [1, 2, 3, 4, 5, 6]);

      notifier.throwError = null;
      await notifier.loadMore();
      expect(notifier.state.asData!.value, [1, 2, 3, 4, 5, 6, 7, 8, 9]);
    });
  });
}
