import 'package:flutter_test/flutter_test.dart';
import 'package:claep/shared/controllers/shared_prefs_provider.dart';
import 'package:claep/shared/services/raw_list_cache.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferenceProvider prefs;

  setUp(() async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final backing = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(),
    );
    prefs = SharedPreferenceProvider(backing);
  });

  test('write dann read liefert dieselbe Liste zurück', () {
    final cache = RawListCache(prefs, 'k');
    cache.write([
      {'a': 1},
      {'a': 2},
    ]);
    expect(cache.read(), [
      {'a': 1},
      {'a': 2},
    ]);
  });

  test('read ohne vorherigen write liefert null', () {
    expect(RawListCache(prefs, 'leer').read(), isNull);
  });

  test('read bei kaputtem JSON liefert null (kein Wurf)', () {
    prefs.setString('k', '}{nonsense');
    expect(RawListCache(prefs, 'k').read(), isNull);
  });

  group('readParsed', () {
    test('parst jeden Eintrag und überspringt werfende', () {
      final cache = RawListCache(prefs, 'p');
      cache.write([
        {'v': 1},
        {'bad': true},
        {'v': 3},
      ]);

      final result = cache.readParsed((json) => json['v'] as int);

      expect(result, [1, 3]);
    });

    test('keepWhere filtert geparste Einträge', () {
      final cache = RawListCache(prefs, 'p');
      cache.write([
        {'v': 1},
        {'v': 2},
        {'v': 3},
      ]);

      final result = cache.readParsed(
        (json) => json['v'] as int,
        keepWhere: (v) => v > 1,
      );

      expect(result, [2, 3]);
    });

    test('liefert null, wenn nichts Brauchbares übrig bleibt', () {
      final cache = RawListCache(prefs, 'p');
      cache.write([
        {'bad': true},
      ]);

      expect(cache.readParsed((json) => json['v'] as int), isNull);
    });

    test('liefert null ohne Cache', () {
      expect(RawListCache(prefs, 'none').readParsed((json) => json), isNull);
    });
  });
}
