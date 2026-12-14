import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:claep/shared/utils/badge_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:claep/features/auth/controllers/auth_provider.dart';

/// Real-time persisted seen posts for the nav-dots, so they disappear as soon
/// as all new posts are scrolled.
final persistedPostsProvider = StateProvider<Set<String>>((ref) => {});

final seenPostsProvider =
    StateNotifierProvider<SeenPostsNotifier, Set<String>>((ref) {
  return SeenPostsNotifier(ref);
});

class SeenPostsNotifier extends StateNotifier<Set<String>> {
  static const _prefsKey = 'seenPostIds';
  static const _seenAtKey = 'seenPostAt';
  static const _firstLoginKey = 'firstLoginAt';

  /// Retention for seen ids. A post can only badge within [kNewBadgeWindowDays]
  /// of its creation, and a post is only ever marked seen at or after creation,
  /// so an id seen longer ago than that window can never affect a badge again.
  /// The extra day absorbs clock skew. Pruning by this age keeps the set bounded
  /// without depending on which posts are currently loaded.
  static const _retention = Duration(days: kNewBadgeWindowDays + 1);

  final Ref _ref;

  bool _isLoaded = false;
  DateTime? _firstLoginAt;

  /// documentId → epoch millis when first marked seen; drives the age-based prune.
  Map<String, int> _seenAt = {};

  SeenPostsNotifier(this._ref) : super({}) {
    _load();
  }

  bool get isLoaded => _isLoaded;

  /// Cutoff for „Neu" badges: first successful login (existing users: first app
  /// start after this field was added). Items with `createdAt < firstLoginAt`
  /// never badge; `null` while unauthenticated, where `isNewPost` hides badges.
  /// The stored value survives a logout, so it is hidden here (e.g. for the
  /// demo guest after a hidden login).
  DateTime? get firstLoginAt =>
      _ref.read(authProvider).isAuthenticated ? _firstLoginAt : null;

  /// Sets the first-login cutoff idempotently. Called on login and on restoring
  /// an existing session.
  Future<void> markFirstLoginIfNeeded() async {
    if (_firstLoginAt != null) return;
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getInt(_firstLoginKey);
    if (existing != null) {
      _firstLoginAt = DateTime.fromMillisecondsSinceEpoch(existing);
    } else {
      final now = DateTime.now();
      await prefs.setInt(_firstLoginKey, now.millisecondsSinceEpoch);
      _firstLoginAt = now;
    }
    // Force a re-emit: _firstLoginAt lives outside the Riverpod state, so
    // without a new set reference the drawer won't rebuild.
    state = {...state};
  }

  /// True when the post is visually seen (no badge).
  bool isSeen(String documentId) => state.contains(documentId);

  /// Persist to disk and update persistedPostsProvider immediately (real-time
  /// nav-dots), but keep the badge until flushPending() (on tab switch).
  void markAsSeen(String documentId) {
    final persisted = _ref.read(persistedPostsProvider.notifier);
    if (persisted.state.contains(documentId)) return;
    persisted.state = {...persisted.state, documentId};
    _seenAt[documentId] = DateTime.now().millisecondsSinceEpoch;
    _save();
  }

  /// Flush persisted posts into visual state, removing badges and re-sorting.
  void flushPending() {
    final persisted = _ref.read(persistedPostsProvider);
    if (state.length == persisted.length && state.containsAll(persisted)) {
      return;
    }
    state = Set.of(persisted);
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();

    final firstLoginMs = prefs.getInt(_firstLoginKey);
    if (firstLoginMs != null) {
      _firstLoginAt = DateTime.fromMillisecondsSinceEpoch(firstLoginMs);
    }

    final ids = prefs.getStringList(_prefsKey) ?? [];
    _seenAt = _decodeSeenAt(prefs.getString(_seenAtKey));

    final nowMs = DateTime.now().millisecondsSinceEpoch;
    // Legacy ids saved before timestamps existed: seed to now so they enter the
    // normal retention window instead of being pruned immediately or kept forever.
    var seeded = false;
    for (final id in ids) {
      if (!_seenAt.containsKey(id)) {
        _seenAt[id] = nowMs;
        seeded = true;
      }
    }

    final kept = _pruneExpired(ids.toSet(), nowMs);

    _ref.read(persistedPostsProvider.notifier).state = kept;
    state = kept;
    _isLoaded = true;

    if (seeded || kept.length != ids.length) {
      await _save();
    }
  }

  /// Keeps only ids seen within [_retention]; drops the rest and their
  /// timestamps. Returns the surviving id set.
  Set<String> _pruneExpired(Set<String> ids, int nowMs) {
    final cutoff = nowMs - _retention.inMilliseconds;
    final kept = {
      for (final id in ids)
        if ((_seenAt[id] ?? 0) >= cutoff) id,
    };
    _seenAt.removeWhere((id, _) => !kept.contains(id));
    return kept;
  }

  Map<String, int> _decodeSeenAt(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((k, v) => MapEntry(k, (v as num).toInt()));
    } catch (_) {
      return {};
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = _ref.read(persistedPostsProvider);
    await prefs.setStringList(_prefsKey, ids.toList());
    _seenAt.removeWhere((id, _) => !ids.contains(id));
    await prefs.setString(_seenAtKey, jsonEncode(_seenAt));
  }
}
