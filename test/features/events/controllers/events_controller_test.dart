import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:claep/features/events/controllers/events_controller.dart';
import 'package:claep/shared/controllers/shared_prefs_provider.dart';
import 'package:claep/shared/services/api_client.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../../helpers/mock_strapi_client.mocks.dart';

@GenerateMocks([StrapiClient])
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late EventsController controller;
  late MockStrapiClient mockClient;

  setUp(() async {
    mockClient = MockStrapiClient();
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final backing = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(),
    );
    controller = EventsController(
      mockClient,
      SharedPreferenceProvider(backing),
    );
  });

  group('EventsController initialization', () {
    test('should initialize with StrapiClient', () {
      expect(controller, isNotNull);
      expect(controller, isA<EventsController>());
    });
  });

  group('fetchEventsByIds', () {
    test('ohne Ids keine Anfrage', () async {
      expect(await controller.fetchEventsByIds([]), isEmpty);
      verifyZeroInteractions(mockClient);
    });

    test('filtert nach den Ids, ohne Zeitfilter', () async {
      when(
        mockClient.get(
          '/api/events',
          queryParams: anyNamed('queryParams'),
          useUserAuth: true,
        ),
      ).thenAnswer((_) async => http.Response('{}', 200));
      when(
        mockClient.parseListResponse(
          any,
          errorMessage: anyNamed('errorMessage'),
        ),
      ).thenReturn([]);

      await controller.fetchEventsByIds([3, 7], useUserAuth: true);

      final query = verify(
        mockClient.get(
          '/api/events',
          queryParams: captureAnyNamed('queryParams'),
          useUserAuth: true,
        ),
      ).captured.single as Map<String, String>;
      expect(query[r'filters[$and][2][id][$in][0]'], '3');
      expect(query[r'filters[$and][2][id][$in][1]'], '7');
      expect(query['pagination[pageSize]'], '2');
      expect(query.keys.where((k) => k.contains('startTime')), isEmpty);
    });
  });

  group('fetchParticipatingEvents', () {
    test('filtert mit User-JWT nach Teilnehmer, ohne Zeitfilter', () async {
      when(
        mockClient.get(
          '/api/events',
          queryParams: anyNamed('queryParams'),
          useUserAuth: true,
        ),
      ).thenAnswer((_) async => http.Response('{}', 200));
      when(
        mockClient.parseListResponse(
          any,
          errorMessage: anyNamed('errorMessage'),
        ),
      ).thenReturn([]);

      await controller.fetchParticipatingEvents(12);

      final query = verify(
        mockClient.get(
          '/api/events',
          queryParams: captureAnyNamed('queryParams'),
          useUserAuth: true,
        ),
      ).captured.single as Map<String, String>;
      expect(query[r'filters[$and][2][participants][id][$eq]'], '12');
      expect(query['pagination[pageSize]'], '100');
      expect(query.keys.where((k) => k.contains('startTime')), isEmpty);
    });
  });
}
