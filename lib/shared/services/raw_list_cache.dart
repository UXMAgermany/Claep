import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:claep/shared/controllers/shared_prefs_provider.dart';

/// Persists a raw JSON list (e.g. a Strapi `data` response). Deliberately raw:
/// parsed back with the existing `fromJson`, so no `toJson` is needed.
class RawListCache {
  final SharedPreferenceProvider _prefs;
  final String key;

  RawListCache(this._prefs, this.key);

  void write(List<dynamic> rawData) {
    try {
      final encoded = jsonEncode(rawData);
      // Skip the write when unchanged — the default feed is re-cached on every
      // pull-to-refresh, usually identically.
      if (encoded == _prefs.getString(key)) return;
      _prefs.setString(key, encoded);
    } catch (e) {
      debugPrint('[RawListCache] write failed for $key: $e');
    }
  }

  List<dynamic>? read() {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is List ? decoded : null;
    } catch (e) {
      debugPrint('[RawListCache] cache unreadable for $key, ignoring: $e');
      return null;
    }
  }

  /// Parses each entry with [parse], skipping ones that throw or fail
  /// [keepWhere]. Returns null when nothing usable remains (no-usable-cache
  /// contract).
  List<T>? readParsed<T>(
    T Function(Map<String, dynamic> json) parse, {
    bool Function(T item)? keepWhere,
  }) {
    final raw = read();
    if (raw == null) return null;
    final result = <T>[];
    for (final item in raw) {
      try {
        final parsed = parse(item as Map<String, dynamic>);
        if (keepWhere == null || keepWhere(parsed)) {
          result.add(parsed);
        }
      } catch (_) {
        // skip individual broken entries
      }
    }
    return result.isEmpty ? null : result;
  }
}
