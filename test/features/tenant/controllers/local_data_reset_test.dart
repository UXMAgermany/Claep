import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/tenant/controllers/local_data_reset.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('löscht beide Speicher außer themeMode, Hintergrundmustern und Shorts-Ton', () async {
    SharedPreferences.setMockInitialValues({
      'themeMode': 'dark',
      'background_image_light': 'large_primary',
      'background_image_dark': 'small_lime',
      'shorts_sound_muted': false,
      'groupFilter_news': 'doc-1',
      'seenPosts': 'x',
    });
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final cached = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(),
    );
    await cached.setString('currentTenant', '{}');
    await cached.setString('news_cache', '[]');
    await cached.setString('themeMode', 'light');

    await LocalDataReset(
      cached: cached,
      legacy: SharedPreferences.getInstance,
    ).clearAllExceptDeviceSettings();

    final legacy = await SharedPreferences.getInstance();
    expect(legacy.getKeys(), {
      'themeMode',
      'background_image_light',
      'background_image_dark',
      'shorts_sound_muted',
    });
    expect(legacy.getString('themeMode'), 'dark');
    expect(legacy.getString('background_image_light'), 'large_primary');
    expect(cached.keys, {'themeMode'});
  });
}
