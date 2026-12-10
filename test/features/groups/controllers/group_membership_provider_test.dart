import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:claep/main.dart' show sharedPreferenceProviderGlobal;
import 'package:claep/shared/controllers/shared_prefs_provider.dart';
import 'package:claep/features/auth/controllers/auth_provider.dart';
import 'package:claep/features/events/controllers/events_provider.dart';
import 'package:claep/features/groups/controllers/group_membership_provider.dart';
import 'package:claep/features/groups/controllers/groups_controller.dart';
import 'package:claep/features/groups/controllers/groups_provider.dart';
import 'package:claep/features/groups/models/group_model.dart';
import 'package:claep/features/news/controllers/news_provider.dart';
import 'package:claep/features/surveys/controllers/surveys_provider.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/shared/services/api_client.dart';

import '../../../helpers/fake_auth_notifier.dart';
import '../../../helpers/mock_strapi_client.mocks.dart';
import '../../../helpers/test_tenant.dart';

final _group = Group(
  id: 1,
  documentId: 'group-1',
  name: 'Sport',
  description: '',
  reviewStatus: GroupReviewStatus.approved,
  createdAt: DateTime(2024),
);

class _LeaveOnlyController extends GroupsController {
  _LeaveOnlyController(super.client);

  @override
  Future<Group> leave(String documentId) async => _group;
}

class _StubGroupsNotifier extends GroupsListNotifier {
  _StubGroupsNotifier(super.controller)
    : super(onlyMine: false, useUserAuth: false);

  @override
  Future<void> refresh() async {}
}

/// Constructions of the list notifiers, keyed by area. Reading a list
/// notifier creates it and fires its first request.
final _created = <String, int>{};

class _StubNewsNotifier extends NewsListNotifier {
  _StubNewsNotifier(super.controller) : super(useUserAuth: false) {
    _created.update('news', (n) => n + 1, ifAbsent: () => 1);
  }

  @override
  Future<void> fetchInitial({bool silent = true}) async {}

  @override
  Future<void> setGroupFilter({String? groupDocumentId}) async {}
}

class _StubEventsNotifier extends EventsListNotifier {
  _StubEventsNotifier(super.controller) : super(useUserAuth: false) {
    _created.update('events', (n) => n + 1, ifAbsent: () => 1);
  }

  @override
  Future<void> fetchInitial({bool silent = true}) async {}

  @override
  Future<void> setGroupFilter({String? groupDocumentId}) async {}
}

class _StubSurveysNotifier extends SurveysListNotifier {
  _StubSurveysNotifier(super.controller) : super(useUserAuth: false) {
    _created.update('surveys', (n) => n + 1, ifAbsent: () => 1);
  }

  @override
  Future<void> fetchInitial({bool silent = true}) async {}

  @override
  Future<void> setGroupFilter({
    String? groupDocumentId,
    bool globalOnly = false,
  }) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(_created.clear);

  test('Gruppe verlassen lädt keine Listen deaktivierter Bereiche', () async {
    // groupFilterProvider still uses the legacy SharedPreferences API.
    SharedPreferences.setMockInitialValues({});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final prefs = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(),
    );
    final container = ProviderContainer(
      overrides: [
        sharedPreferenceProviderGlobal.overrideWithValue(
          SharedPreferenceProvider(prefs),
        ),
        featuresOverride({TenantFeature.groups, TenantFeature.news}),
        strapiClientProvider.overrideWithValue(MockStrapiClient()),
        authProvider.overrideWith(
          (ref) => FakeAuthNotifier(ref.read(sessionManagerProvider), ref),
        ),
        groupsControllerProvider.overrideWith(
          (ref) => _LeaveOnlyController(ref.read(strapiClientProvider)),
        ),
        allGroupsProvider.overrideWith(
          (ref) => _StubGroupsNotifier(ref.read(groupsControllerProvider)),
        ),
        myGroupsProvider.overrideWith(
          (ref) => _StubGroupsNotifier(ref.read(groupsControllerProvider)),
        ),
        newsListProvider.overrideWith(
          (ref) => _StubNewsNotifier(ref.read(newsControllerProvider)),
        ),
        eventsListProvider.overrideWith(
          (ref) => _StubEventsNotifier(ref.read(eventsControllerProvider)),
        ),
        surveysListProvider.overrideWith(
          (ref) => _StubSurveysNotifier(ref.read(surveysControllerProvider)),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container.read(groupMembershipProvider('group-1')).leave();

    expect(_created['news'], 1);
    expect(_created['events'], isNull);
    expect(_created['surveys'], isNull);
  });
}
