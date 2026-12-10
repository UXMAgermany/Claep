import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:claep/features/events/models/event_model.dart';
import 'package:claep/shared/controllers/shared_prefs_provider.dart';
import 'package:claep/shared/models/app_exception.dart';
import 'package:claep/shared/models/comment_model.dart';
import 'package:claep/shared/services/api_client.dart';
import 'package:claep/shared/services/error_handler.dart';
import 'package:claep/shared/services/raw_list_cache.dart';

/// Two separate Strapi queries (`future`: `startTime >= now` asc; `past`:
/// `startTime < now` desc). A single `startTime:asc` query would, at a small
/// `pageSize`, return only oldest events with no future ones to sort to the
/// end client-side — hence two phases.
enum EventTimeFilter { future, past }

class EventsController {
  static const _cacheKey = 'cached_events_feed';

  final StrapiClient _client;
  final SharedPreferenceProvider _prefs;

  EventsController(this._client, this._prefs);

  late final RawListCache _cache = RawListCache(_prefs, _cacheKey);

  /// Omitting [timeFilter] returns all events sorted `startTime:asc`
  /// (legacy callers, tests).
  Future<List<EventEntry>> fetchEvents({
    int pageSize = 10,
    int page = 1,
    Set<EventCategory>? categories,
    EventTimeFilter? timeFilter,
    String? groupDocumentId,
    bool useUserAuth = false,
  }) async {
    try {
      final nowIso = DateTime.now().toUtc().toIso8601String();
      final sort = switch (timeFilter) {
        EventTimeFilter.past => 'startTime:desc',
        EventTimeFilter.future || null => 'startTime:asc',
      };

      final queryParameters = {
        'pagination[pageSize]': pageSize.toString(),
        'pagination[page]': page.toString(),
        'sort': sort,
        ..._listPopulate,
      };

      if (categories != null && categories.isNotEmpty) {
        for (int i = 0; i < categories.length; i++) {
          queryParameters['filters[category][\$in][$i]'] =
              categories.elementAt(i).toJson();
        }
      }

      if (groupDocumentId != null) {
        queryParameters['filters[group][documentId][\$eq]'] = groupDocumentId;
      }

      queryParameters.addAll(_availabilityFilters(nowIso));

      if (timeFilter == EventTimeFilter.future) {
        queryParameters['filters[\$and][2][startTime][\$gte]'] = nowIso;
      } else if (timeFilter == EventTimeFilter.past) {
        queryParameters['filters[\$and][2][startTime][\$lt]'] = nowIso;
      }

      final response = await _client.get(
        '/api/events',
        queryParams: queryParameters,
        useUserAuth: useUserAuth,
      );

      final data = _client.parseListResponse(
        response,
        errorMessage: 'Hoppla, die Events konnten nicht geladen werden.',
      );

      if (page == 1 &&
          timeFilter == EventTimeFilter.future &&
          (categories == null || categories.isEmpty) &&
          groupDocumentId == null) {
        _cache.write(data);
      }

      return _parseEvents(data);
    } catch (e) {
      debugPrint("Failed to parse events. Error: ${e.toString()}");
      throw AppException(ErrorHandler.parseContentLoadError(e));
    }
  }

  /// Fetches events by their numeric ids, independent of the paginated feed.
  /// „Gemerkt" needs saved events even when they fall outside the loaded
  /// window.
  Future<List<EventEntry>> fetchEventsByIds(
    List<int> ids, {
    bool useUserAuth = false,
  }) async {
    if (ids.isEmpty) return [];
    return _fetchUserEvents(
      {
        for (int i = 0; i < ids.length; i++)
          'filters[\$and][2][id][\$in][$i]': ids[i].toString(),
      },
      pageSize: ids.length,
      useUserAuth: useUserAuth,
    );
  }

  /// Upper bound for „Zugesagt"; the list is not paginated.
  static const _participatingPageSize = 100;

  /// Fetches the events [userId] participates in, independent of the
  /// paginated feed, so „Zugesagt" also shows events outside the loaded
  /// window. Filtering on `participants` needs the user JWT: the CMS rejects
  /// it for the app token with 400 "Invalid key participants".
  Future<List<EventEntry>> fetchParticipatingEvents(int userId) {
    return _fetchUserEvents(
      {'filters[\$and][2][participants][id][\$eq]': userId.toString()},
      pageSize: _participatingPageSize,
      useUserAuth: true,
    );
  }

  /// Same availability filters as [fetchEvents], but no time filter, so past
  /// and future events both appear. [filters] must use `filters[$and][2]`.
  Future<List<EventEntry>> _fetchUserEvents(
    Map<String, String> filters, {
    required int pageSize,
    required bool useUserAuth,
  }) async {
    try {
      final queryParameters = {
        'pagination[pageSize]': pageSize.toString(),
        'sort': 'startTime:asc',
        ..._listPopulate,
        ..._availabilityFilters(DateTime.now().toUtc().toIso8601String()),
        ...filters,
      };

      final response = await _client.get(
        '/api/events',
        queryParams: queryParameters,
        useUserAuth: useUserAuth,
      );

      final data = _client.parseListResponse(
        response,
        errorMessage: 'Hoppla, die Events konnten nicht geladen werden.',
      );

      return _parseEvents(data);
    } catch (e) {
      debugPrint("Failed to fetch user events. Error: ${e.toString()}");
      throw AppException(ErrorHandler.parseContentLoadError(e));
    }
  }

  static const _listPopulate = {
    'populate[image]': 'true',
    'populate[participants]': 'true',
    'populate[templateEvent]': 'true',
    'populate[group][fields][0]': 'documentId',
    'populate[group][fields][1]': 'name',
    'populate[contentBlocks][on][event.text-block][populate]': '*',
    'populate[contentBlocks][on][event.media-block][populate]': '*',
  };

  /// expiresAt = series end, publishAt = publication: select only generally
  /// available events. Occupies `filters[$and][0]` and `[1]`.
  static Map<String, String> _availabilityFilters(String nowIso) => {
        'filters[\$and][0][\$or][0][expiresAt][\$null]': 'true',
        'filters[\$and][0][\$or][1][expiresAt][\$gt]': nowIso,
        'filters[\$and][1][\$or][0][publishAt][\$null]': 'true',
        'filters[\$and][1][\$or][1][publishAt][\$lte]': nowIso,
      };

  List<EventEntry> _parseEvents(List<dynamic> data) {
    final events = <EventEntry>[];
    for (final item in data) {
      try {
        events.add(
          EventEntry.fromJson(item as Map<String, dynamic>, _client.baseUrl),
        );
      } catch (e) {
        debugPrint("Failed to parse event entry: $e");
      }
    }
    return events;
  }

  /// Reads the cached default feed (page 1, unfiltered future events).
  List<EventEntry>? readCachedEvents() {
    return _cache.readParsed(
      (json) => EventEntry.fromJson(json, _client.baseUrl),
    );
  }

  Future<EventEntry> fetchEventById(
    String documentId, {
    bool useUserAuth = false,
  }) async {
    try {
      final response = await _client.get(
        '/api/events/$documentId',
        queryParams: {
          'populate[image]': 'true',
          'populate[participants]': 'true',
          'populate[comments][populate]': 'author',
          'populate[templateEvent]': 'true',
          'populate[group][fields][0]': 'documentId',
          'populate[group][fields][1]': 'name',
          'populate[contentBlocks][on][event.text-block][populate]': '*',
          'populate[contentBlocks][on][event.media-block][populate]': '*',
        },
        useUserAuth: useUserAuth,
      );

      final data = _client.parseSingleResponse(
        response,
        errorMessage:
            "Hoppla, hier stimmt was nicht mit der Verbindung. Versuch's später nochmal.",
      );

      return EventEntry.fromJson(data, _client.baseUrl);
    } catch (e) {
      debugPrint("Failed to parse event. Error: ${e.toString()}");
      throw AppException(
        'Fehler beim Laden des Events. Check deine Internetverbindung.',
      );
    }
  }

  /// `POST /join` checks the `signupClosesAt` deadline server-side; a passed
  /// deadline returns 403 with a specific message.
  Future<EventEntry> addParticipant(
    String eventDocumentId,
    String userId,
  ) async {
    try {
      final response = await _client.post(
        '/api/events/$eventDocumentId/join',
        useUserAuth: true,
      );

      if (response.statusCode == 403) {
        throw AppException(_extractError(response.body) ??
            'Die Anmeldung für dieses Event ist geschlossen.');
      }

      _client.assertSuccess(
        response,
        errorMessage:
            "Zusagen hat nicht geklappt. Versuch's nochmal.",
      );

      return await fetchEventById(eventDocumentId, useUserAuth: true);
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException(ErrorHandler.parseError(e));
    }
  }

  /// `DELETE /leave` is always accepted — you can leave even after the
  /// signup deadline has passed.
  Future<EventEntry> removeParticipant(
    String eventDocumentId,
    String userId,
  ) async {
    try {
      final response = await _client.delete(
        '/api/events/$eventDocumentId/leave',
        useUserAuth: true,
      );

      _client.assertSuccess(
        response,
        errorMessage:
            "Absagen hat nicht geklappt. Versuch's nochmal.",
      );

      return await fetchEventById(eventDocumentId, useUserAuth: true);
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException(ErrorHandler.parseError(e));
    }
  }

  String? _extractError(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final err = decoded['error'];
        if (err is Map<String, dynamic>) {
          final msg = err['message'];
          if (msg is String && msg.isNotEmpty) return msg;
        }
      }
    } catch (_) {
    }
    return null;
  }

  Future<void> addSavedEvent(int userId, int eventId) async {
    try {
      final response = await _client.put(
        '/api/users/$userId',
        body: {
          'savedEvents': {
            'connect': [eventId],
          },
        },
        useUserAuth: true,
      );

      _client.assertSuccess(
        response,
        errorMessage:
            "Merken hat nicht geklappt. Versuch's nochmal.",
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException(ErrorHandler.parseError(e));
    }
  }

  Future<void> removeSavedEvent(int userId, int eventId) async {
    try {
      final response = await _client.put(
        '/api/users/$userId',
        body: {
          'savedEvents': {
            'disconnect': [eventId],
          },
        },
        useUserAuth: true,
      );

      _client.assertSuccess(
        response,
        errorMessage:
            "Entfernen aus „Gemerkt“ hat nicht geklappt. Versuch's nochmal.",
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException(ErrorHandler.parseError(e));
    }
  }

  Future<void> incrementViewCount(String documentId) async {
    try {
      await _client.post(
        '/api/events/$documentId/view',
        useUserAuth: true,
      );
    } catch (e) {
      // View count is not critical; swallow.
      debugPrint('Error incrementing event view count: $e');
    }
  }

  Future<EventEntry> addComment(
    String eventDocumentId,
    String text,
    int userId,
    List<Comment> currentComments,
  ) async {
    try {
      final currentCommentData = currentComments
          .where((comment) => comment.author != null)
          .map((comment) {
        return {
          'text': comment.text,
          'timestamp': comment.timestamp.toIso8601String(),
          'author': {
            'connect': [comment.author!.id],
          },
        };
      }).toList();

      final response = await _client.put(
        '/api/events/$eventDocumentId',
        body: {
          'data': {
            'comments': [
              ...currentCommentData,
              {
                'text': text,
                'author': {
                  'connect': [userId],
                },
                'timestamp': DateTime.now().toIso8601String(),
              },
            ],
          },
        },
        useUserAuth: true,
      );

      _client.assertSuccess(
        response,
        errorMessage:
            'Kommentar konnte nicht hinzugefügt werden (${response.statusCode})',
      );

      return await fetchEventById(eventDocumentId, useUserAuth: true);
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException(ErrorHandler.parseError(e));
    }
  }

  /// Backend authorizes: only the comment author or a JUP! admin may
  /// delete; others get a 403.
  Future<EventEntry> deleteComment(
    String eventDocumentId,
    int commentId,
  ) async {
    try {
      final response = await _client.delete(
        '/api/events/$eventDocumentId/comments/$commentId',
        useUserAuth: true,
      );

      if (response.statusCode == 403) {
        throw AppException('Du darfst diesen Kommentar nicht löschen.');
      }

      _client.assertSuccess(
        response,
        errorMessage:
            "Hoppla, dein Kommentar konnte nicht gelöscht werden. Versuch's später nochmal.",
      );

      return await fetchEventById(eventDocumentId, useUserAuth: true);
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException(ErrorHandler.parseError(e));
    }
  }
}
