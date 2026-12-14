import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/events/controllers/events_provider.dart';
import 'package:claep/features/events/models/event_model.dart';
import 'package:claep/shared/models/comment_model.dart';

EventEntry _event({List<Comment> comments = const []}) => EventEntry(
  id: 1,
  documentId: 'doc-1',
  category: EventCategory.other,
  title: 'Event',
  location: 'Ort',
  startTime: DateTime(2026, 11),
  createdAt: DateTime(2026),
  comments: comments,
);

void main() {
  final listEntry = _event();
  final loaded = _event(
    comments: [Comment(id: 1, text: 'Hallo', timestamp: DateTime(2026))],
  );
  final afterAction = _event();

  test('lädt noch: Listen-Event, Ladezustand', () {
    final result = resolveDetailEvent(
      listEntry: listEntry,
      actionResult: null,
      loaded: const AsyncLoading(),
    );
    expect(result.event, same(listEntry));
    expect(result.isLoadingDetails, isTrue);
  });

  test('geladen: volles Event mit Kommentaren', () {
    final result = resolveDetailEvent(
      listEntry: listEntry,
      actionResult: null,
      loaded: AsyncData(loaded),
    );
    expect(result.event, same(loaded));
    expect(result.isLoadingDetails, isFalse);
  });

  test('Fehler: still zurück aufs Listen-Event', () {
    final result = resolveDetailEvent(
      listEntry: listEntry,
      actionResult: null,
      loaded: AsyncError(Exception('offline'), StackTrace.empty),
    );
    expect(result.event, same(listEntry));
    expect(result.isLoadingDetails, isFalse);
  });

  test('nicht abgefragt (Demo-Event): Listen-Event, kein Laden', () {
    final result = resolveDetailEvent(
      listEntry: listEntry,
      actionResult: null,
      loaded: null,
    );
    expect(result.event, same(listEntry));
    expect(result.isLoadingDetails, isFalse);
  });

  test('nach einer Aktion gewinnt deren Ergebnis', () {
    final result = resolveDetailEvent(
      listEntry: listEntry,
      actionResult: afterAction,
      loaded: AsyncData(loaded),
    );
    expect(result.event, same(afterAction));
    expect(result.isLoadingDetails, isFalse);
  });
}
