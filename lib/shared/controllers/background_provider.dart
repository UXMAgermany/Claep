import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:claep/shared/models/background_pattern.dart';

class BackgroundState {
  final BackgroundPattern? light;
  final BackgroundPattern? dark;

  const BackgroundState({this.light, this.dark});

  static const _unset = Object();

  BackgroundState copyWith({Object? light = _unset, Object? dark = _unset}) {
    return BackgroundState(
      light: identical(light, _unset)
          ? this.light
          : light as BackgroundPattern?,
      dark: identical(dark, _unset) ? this.dark : dark as BackgroundPattern?,
    );
  }

  BackgroundPattern? resolve(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;
}

final backgroundProvider =
    StateNotifierProvider<BackgroundNotifier, BackgroundState>((ref) {
      return BackgroundNotifier()..load();
    });

class BackgroundNotifier extends StateNotifier<BackgroundState> {
  BackgroundNotifier() : super(const BackgroundState());

  static const lightKey = 'background_image_light';
  static const darkKey = 'background_image_dark';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    state = BackgroundState(
      light: BackgroundPattern.fromKey(prefs.getString(lightKey)),
      dark: BackgroundPattern.fromKey(prefs.getString(darkKey)),
    );
  }

  Future<void> setLightBackground(BackgroundPattern? pattern) async {
    await _persist(lightKey, pattern);
    state = state.copyWith(light: pattern);
  }

  Future<void> setDarkBackground(BackgroundPattern? pattern) async {
    await _persist(darkKey, pattern);
    state = state.copyWith(dark: pattern);
  }

  Future<void> _persist(String prefsKey, BackgroundPattern? pattern) async {
    final prefs = await SharedPreferences.getInstance();
    if (pattern == null) {
      await prefs.remove(prefsKey);
    } else {
      await prefs.setString(prefsKey, pattern.key);
    }
  }
}
