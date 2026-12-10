import 'package:claep/features/shorts/controllers/shorts_provider.dart';
import 'package:claep/shared/controllers/background_provider.dart';
import 'package:claep/shared/controllers/theme_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Removes everything a Gemeinde left on the device. Works as an allowlist:
/// a new pref key is tenant-specific unless it is added to
/// [deviceSettingKeys].
///
/// The app uses both the legacy [SharedPreferences] API and
/// [SharedPreferencesWithCache]; they are separate stores on Android and
/// iOS, so both are cleared.
class LocalDataReset {
  LocalDataReset({required this._cached, required this._legacy});

  final SharedPreferencesWithCache _cached;
  final Future<SharedPreferences> Function() _legacy;

  /// Device-wide settings that survive a change of Gemeinde.
  static const Set<String> deviceSettingKeys = {
    ThemeNotifier.prefsKey,
    BackgroundNotifier.lightKey,
    BackgroundNotifier.darkKey,
    SoundMuteNotifier.prefsKey,
  };

  Future<void> clearAllExceptDeviceSettings() async {
    for (final key in _cached.keys.toList()) {
      if (!deviceSettingKeys.contains(key)) await _cached.remove(key);
    }

    final legacy = await _legacy();
    for (final key in legacy.getKeys().toList()) {
      if (!deviceSettingKeys.contains(key)) await legacy.remove(key);
    }
  }
}
