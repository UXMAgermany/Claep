import 'package:flutter/material.dart';
import 'package:claep/features/news/models/news_model.dart';
import 'package:claep/shared/controllers/shared_prefs_provider.dart';
import 'package:claep/shared/models/app_exception.dart';
import 'package:claep/shared/services/api_client.dart';
import 'package:claep/shared/services/error_handler.dart';
import 'package:claep/shared/services/raw_list_cache.dart';

class NewsController {
  static const _cacheKey = 'cached_news_feed';

  final StrapiClient _client;
  final SharedPreferenceProvider _prefs;

  NewsController(this._client, this._prefs);

  late final RawListCache _cache = RawListCache(_prefs, _cacheKey);

  /// [groupDocumentId] restricts to one group's posts; null uses the CMS
  /// default visibility (unauth → global; auth → global + own groups; JUZ-Admin
  /// → all). [useUserAuth] must be `false` when logged out or the Strapi client
  /// throws (no JWT).
  Future<List<NewsEntry>> fetchNews({
    int pageSize = 25,
    int page = 1,
    NewsCategory? category,
    String? groupDocumentId,
    bool useUserAuth = false,
  }) async {
    try {
      final queryParameters = {
        'pagination[pageSize]': pageSize.toString(),
        'pagination[page]': page.toString(),
        'sort': 'createdAt:desc',
        // `populate=*` is shallow in Strapi 5: dynamic-zone component media
        // needs explicit nested populate, and each type listed under `[on]`.
        'populate[image]': 'true',
        'populate[author]': 'true',
        'populate[group][fields][0]': 'documentId',
        'populate[group][fields][1]': 'name',
        'populate[contentBlocks][on][news.text-block][populate]': '*',
        'populate[contentBlocks][on][news.media-block][populate]': '*',
      };

      if (category != null) {
        queryParameters['filters[category][\$eq]'] = category.toJson();
      }

      if (groupDocumentId != null) {
        queryParameters['filters[group][documentId][\$eq]'] = groupDocumentId;
      }

      queryParameters['filters[\$or][0][publishAt][\$null]'] = 'true';
      queryParameters['filters[\$or][1][publishAt][\$lte]'] = DateTime.now()
          .toUtc()
          .toIso8601String();

      final response = await _client.get(
        '/api/news-posts',
        queryParams: queryParameters,
        useUserAuth: useUserAuth,
      );

      final data = _client.parseListResponse(
        response,
        errorMessage: 'Die News konnten nicht geladen werden.',
      );

      if (page == 1 && category == null && groupDocumentId == null) {
        _cache.write(data);
      }

      List<NewsEntry> news = [];
      for (var item in data) {
        try {
          news.add(
            NewsEntry.fromJson(item as Map<String, dynamic>, _client.baseUrl),
          );
        } catch (e) {
          debugPrint("Failed to parse news entry: $e");
          continue;
        }
      }

      // Sort by effective visibility time (publishAt ?? createdAt) so scheduled
      // posts sit at their visible slot. Server createdAt:desc stays tiebreaker.
      news.sort((a, b) => b.effectiveDate.compareTo(a.effectiveDate));

      return news;
    } catch (e) {
      debugPrint("Failed to parse news. Error: ${e.toString()}");
      throw AppException(ErrorHandler.parseContentLoadError(e));
    }
  }

  /// Reads the cached default feed (page 1, unfiltered).
  List<NewsEntry>? readCachedNews() {
    return _cache.readParsed(
      (json) => NewsEntry.fromJson(json, _client.baseUrl),
    );
  }

  Future<void> incrementViewCount(String documentId) async {
    try {
      await _client.post(
        '/api/news-posts/$documentId/view',
        useUserAuth: true,
      );
    } catch (e) {
      // View count is not critical; swallow.
      debugPrint('Error incrementing news view count: $e');
    }
  }

  Future<NewsEntry> fetchNewsById(
    String documentId, {
    bool useUserAuth = false,
  }) async {
    try {
      final response = await _client.get(
        '/api/news-posts/$documentId',
        queryParams: {
          'populate[image]': 'true',
          'populate[author]': 'true',
          'populate[group][fields][0]': 'documentId',
          'populate[group][fields][1]': 'name',
          'populate[contentBlocks][on][news.text-block][populate]': '*',
          'populate[contentBlocks][on][news.media-block][populate]': '*',
        },
        useUserAuth: useUserAuth,
      );

      final data = _client.parseSingleResponse(
        response,
        errorMessage:
            'Hoppla, die Neuigkeit konnte nicht geladen werden. Versuch\'s später nochmal.',
      );

      return NewsEntry.fromJson(data, _client.baseUrl);
    } catch (e) {
      throw AppException(
        'Hoppla, hier stimmt was nicht mit der Verbindung. Check deine Internetverbindung.',
      );
    }
  }

  /// Exclusive thumbs up/down toggle. [value] is 'up', 'down' or null (clears);
  /// mirrors the survey vote pattern (connect/disconnect server-side).
  Future<void> rate(String documentId, String? value) async {
    final response = await _client.put(
      '/api/news-posts/$documentId/rate',
      body: {'value': value},
      useUserAuth: true,
    );
    _client.assertSuccess(response, errorMessage: 'Bewertung fehlgeschlagen.');
  }

  /// Returns null when not logged in or on error — the feedback UI degrades
  /// to "unrated".
  Future<String?> fetchRating(String documentId, String? myDocumentId) async {
    if (myDocumentId == null) return null;
    try {
      final response = await _client.get(
        '/api/news-posts/$documentId',
        queryParams: {
          'populate[positiveRatedBy][fields][0]': 'documentId',
          'populate[negativeRatedBy][fields][0]': 'documentId',
        },
        useUserAuth: true,
      );
      if (response.statusCode != 200) return null;
      final data = _client.parseSingleResponse(response);

      bool contains(String key) {
        final rel = data[key];
        final list = rel is Map
            ? (rel['data'] as List? ?? const [])
            : (rel as List? ?? const []);
        return list.whereType<Map>().any((e) {
          final m = (e['attributes'] as Map?) ?? e;
          return (e['documentId'] ?? m['documentId']) == myDocumentId;
        });
      }

      if (contains('positiveRatedBy')) return 'up';
      if (contains('negativeRatedBy')) return 'down';
      return null;
    } catch (_) {
      return null;
    }
  }
}
