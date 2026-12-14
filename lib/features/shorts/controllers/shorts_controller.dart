import 'package:flutter/foundation.dart';
import 'package:claep/features/shorts/models/shorts_model.dart';
import 'package:claep/shared/controllers/shared_prefs_provider.dart';
import 'package:claep/shared/models/app_exception.dart';
import 'package:claep/shared/services/api_client.dart';
import 'package:claep/shared/services/error_handler.dart';
import 'package:claep/shared/services/raw_list_cache.dart';

class ShortsController {
  static const _cacheKey = 'cached_shorts_feed';

  final StrapiClient _client;
  final SharedPreferenceProvider _prefs;

  ShortsController(this._client, this._prefs);

  late final RawListCache _cache = RawListCache(_prefs, _cacheKey);

  /// Fetch all published shorts from the CMS
  Future<List<ShortsEntry>> fetchShorts({
    int pageSize = 25,
    int page = 1,
  }) async {
    try {
      final response = await _client.get(
        '/api/shorts',
        queryParams: {
          'pagination[pageSize]': pageSize.toString(),
          'pagination[page]': page.toString(),
          'sort': 'publishedAt:desc',
          'populate': '*',
          'filters[\$or][0][publishAt][\$null]': 'true',
          'filters[\$or][1][publishAt][\$lte]':
              DateTime.now().toUtc().toIso8601String(),
        },
      );

      final data = _client.parseListResponse(
        response,
        errorMessage: 'Die Shorts konnten nicht geladen werden.',
      );

      // Cache only the default feed (page 1, no active filters).
      if (page == 1) {
        _cache.write(data);
      }

      List<ShortsEntry> shorts = [];
      for (var item in data) {
        try {
          final short = ShortsEntry.fromJson(
              item as Map<String, dynamic>, _client.baseUrl);
          if (short.videoUrl != null && short.videoUrl!.isNotEmpty) {
            shorts.add(short);
          } else {
            debugPrint("Skipping short without video: ${short.documentId}");
          }
        } catch (e) {
          debugPrint("Failed to parse shorts entry: $e");
          continue;
        }
      }

      // Sort by effective visibility time (publishAt ?? createdAt) so scheduled
      // shorts sit at the slot when they became visible, not at their
      // publishedAt time. Server-sort remains the tiebreaker.
      shorts.sort((a, b) => b.effectiveDate.compareTo(a.effectiveDate));

      return shorts;
    } catch (e) {
      debugPrint("Failed to parse shorts. Error: ${e.toString()}");
      throw AppException(ErrorHandler.parseContentLoadError(e));
    }
  }

  /// Reads the cached default feed (page 1). Returns null when no cache exists
  /// or it is unreadable. Uses the same parser as the fetch and applies the
  /// same video guard, so the offline list matches what was shown online.
  List<ShortsEntry>? readCachedShorts() {
    final cached = _cache.readParsed(
      (json) => ShortsEntry.fromJson(json, _client.baseUrl),
      keepWhere: (s) => s.videoUrl != null && s.videoUrl!.isNotEmpty,
    );
    // Match fetchShorts' ordering so the cache-first preview shows the same
    // items in the same order as the list after the network fetch resolves.
    cached?.sort((a, b) => b.effectiveDate.compareTo(a.effectiveDate));
    return cached;
  }

  /// Fetch a single shorts entry by document ID
  Future<ShortsEntry> fetchShortsById(String documentId) async {
    try {
      final response = await _client.get(
        '/api/shorts/$documentId',
        queryParams: {'populate': '*'},
      );

      final data = _client.parseSingleResponse(
        response,
        errorMessage:
            'Hoppla, das Video konnte nicht geladen werden. Versuch\'s später nochmal.',
      );

      final short = ShortsEntry.fromJson(data, _client.baseUrl);

      if (short.videoUrl == null || short.videoUrl!.isEmpty) {
        throw AppException('Dieses Video ist nicht mehr verfügbar.');
      }

      return short;
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException(
        'Hoppla, das Video konnte nicht geladen werden. Versuch\'s später nochmal.',
      );
    }
  }

  /// Increment view count for a shorts entry
  Future<void> incrementViewCount(String documentId) async {
    try {
      await _client.post(
        '/api/shorts/$documentId/view',
        useUserAuth: true,
      );
    } catch (e) {
      // Silently fail - view count is not critical
      debugPrint('Error incrementing view count: $e');
    }
  }
}
