import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:claep/features/surveys/controllers/surveys_controller.dart';
import 'package:claep/features/surveys/data/demo_survey_votes.dart';
import 'package:claep/features/surveys/models/survey_model.dart';
import 'package:claep/shared/controllers/shared_prefs_provider.dart';
import 'package:claep/shared/services/api_client.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../../helpers/mock_strapi_client.mocks.dart';

@GenerateMocks([StrapiClient])
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SurveysController controller;
  late MockStrapiClient mockClient;

  setUp(() async {
    mockClient = MockStrapiClient();
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final backing = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(),
    );
    controller = SurveysController(
      mockClient,
      SharedPreferenceProvider(backing),
    );
  });

  group('SurveysController initialization', () {
    test('should initialize with StrapiClient', () {
      expect(controller, isNotNull);
      expect(controller, isA<SurveysController>());
    });
  });

  group('fetchSurveyById', () {
    final yesNoSurvey = {
      'id': 1,
      'documentId': 'doc-1',
      'title': 'Umfrage',
      'type': 'yes-no',
      'expiresAt': '2099-01-01T00:00:00.000Z',
      'createdAt': '2026-01-01T00:00:00.000Z',
    };

    setUp(() {
      when(
        mockClient.get(
          any,
          queryParams: anyNamed('queryParams'),
          useUserAuth: anyNamed('useUserAuth'),
        ),
      ).thenAnswer((_) async => http.Response('{}', 200));
      when(
        mockClient.parseSingleResponse(
          any,
          errorMessage: anyNamed('errorMessage'),
        ),
      ).thenReturn(yesNoSurvey);
      when(mockClient.baseUrl).thenReturn('http://cms.test');
    });

    test('ohne Demo bleiben die Stimmen aus dem CMS', () async {
      final survey = await controller.fetchSurveyById('doc-1');
      expect(survey.totalVotes, 0);
    });

    test('Demo-Gast bekommt die simulierten Stimmen', () async {
      final demo = SurveysController(
        mockClient,
        SharedPreferenceProvider(
          await SharedPreferencesWithCache.create(
            cacheOptions: const SharedPreferencesWithCacheOptions(),
          ),
        ),
        simulateDemoVotes: true,
      );
      final survey = await demo.fetchSurveyById('doc-1');
      final expected = SurveyEntry.fromJson(
        withDemoVotes(yesNoSurvey),
        'http://cms.test',
      );
      expect(survey.yesVoteCount, expected.yesVoteCount);
      expect(survey.noVoteCount, expected.noVoteCount);
      expect(survey.totalVotes, greaterThan(0));
    });
  });

  group('incrementViewCount', () {
    test('posts to /api/surveys/<docId>/view with user auth', () async {
      when(
        mockClient.post(
          any,
          body: anyNamed('body'),
          queryParams: anyNamed('queryParams'),
          useUserAuth: anyNamed('useUserAuth'),
        ),
      ).thenAnswer((_) async => http.Response('{}', 200));

      await controller.incrementViewCount('doc-1');

      verify(
        mockClient.post('/api/surveys/doc-1/view', useUserAuth: true),
      ).called(1);
    });

    test('silently swallows errors', () async {
      when(
        mockClient.post(
          any,
          body: anyNamed('body'),
          queryParams: anyNamed('queryParams'),
          useUserAuth: anyNamed('useUserAuth'),
        ),
      ).thenThrow(Exception('boom'));

      // Should not rethrow
      await controller.incrementViewCount('doc-1');
    });
  });
}
