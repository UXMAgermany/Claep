import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists the chosen Gemeinde. An unreadable entry counts as "no tenant",
/// so the user lands on the selection instead of a crash at startup.
class TenantStorage {
  TenantStorage(this._prefs);

  final SharedPreferencesWithCache _prefs;

  static const key = 'currentTenant';

  TenantConfig? load() {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    try {
      return TenantConfig.fromJson(json.decode(raw) as Map<String, dynamic>);
    } catch (e) {
      debugPrint('[Tenant] stored tenant is unreadable, ignoring it: $e');
      return null;
    }
  }

  Future<void> save(TenantConfig tenant) =>
      _prefs.setString(key, json.encode(tenant.toJson()));
}
