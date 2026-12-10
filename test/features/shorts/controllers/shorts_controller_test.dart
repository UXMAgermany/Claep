import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/shorts/controllers/shorts_controller.dart';
import 'package:claep/shared/controllers/shared_prefs_provider.dart';
import 'package:claep/shared/services/raw_list_cache.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../../helpers/mock_strapi_client.mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Mirrors ShortsController._cacheKey.
  const cacheKey = 'cached_shorts_feed';

  late SharedPreferenceProvider prefs;
  late MockStrapiClient client;
  late ShortsController controller;

  Map<String, dynamic> shortJson({
    required String id,
    String? publishAt,
    String? publishedAt,
    String createdAt = '2024-01-01T00:00:00.000Z',
  }) => {
    'documentId': id,
    'title': 'Short $id',
    'viewCount': 0,
    'createdAt': createdAt,
    'publishedAt': publishedAt,
    'publishAt': publishAt,
    'video': {
      'id': 1,
      'documentId': 'v-$id',
      'name': '$id.mp4',
      'url': 'http://example.com/$id.mp4',
      'width': 1080,
      'height': 1920,
    },
  };

  setUp(() async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final backing = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(),
    );
    prefs = SharedPreferenceProvider(backing);
    client = MockStrapiClient();
    when(client.baseUrl).thenReturn('http://example.com');
    controller = ShortsController(client, prefs);
  });

  group('readCachedShorts', () {
    test('sorts by effectiveDate desc, matching fetchShorts', () {
      // Stored out of order; effective dates: a=Mar, b=Jan, c=Feb.
      RawListCache(prefs, cacheKey).write([
        shortJson(id: 'b', publishedAt: '2024-01-01T00:00:00.000Z'),
        shortJson(id: 'a', publishAt: '2024-03-01T00:00:00.000Z'),
        shortJson(id: 'c', publishAt: '2024-02-01T00:00:00.000Z'),
      ]);

      final result = controller.readCachedShorts();

      expect(result?.map((s) => s.documentId).toList(), ['a', 'c', 'b']);
    });

    test('returns null when no cache exists', () {
      expect(controller.readCachedShorts(), isNull);
    });
  });
}
