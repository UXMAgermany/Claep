import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Deprecated "global only" sentinel; kept solely so `_load` can migrate away
/// persisted legacy values.
const String _legacyGlobalOnly = '__global_only__';

/// Group dropdown filter: `null` = „Alle" (backend's default mix of global +
/// own-group posts), otherwise the selected group's `documentId`. Keyed per
/// feature (`'news'`/`'events'`/`'surveys'`) so each persists its own filter.
class GroupFilterNotifier extends StateNotifier<String?> {
  final String featureKey;

  GroupFilterNotifier(this.featureKey) : super(null) {
    _load();
  }

  String get _prefsKey => 'groupFilter_$featureKey';

  void set(String? value) {
    state = value;
    _save();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    // Empty string means "not set" — shared_prefs conflates null and "" on
    // some platforms.
    if (raw == null || raw.isEmpty) return;
    // Migration: the „Nur globale" option is gone; discard a persisted legacy
    // value so the user isn't stuck without a UI way back to „Alle".
    if (raw == _legacyGlobalOnly) {
      await prefs.remove(_prefsKey);
      return;
    }
    state = raw;
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final value = state;
    if (value == null) {
      await prefs.remove(_prefsKey);
    } else {
      await prefs.setString(_prefsKey, value);
    }
  }
}

final groupFilterProvider =
    StateNotifierProvider.family<GroupFilterNotifier, String?, String>((
      ref,
      featureKey,
    ) {
      return GroupFilterNotifier(featureKey);
    });
