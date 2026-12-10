import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/auth/controllers/auth_provider.dart';
import 'package:claep/features/auth/models/auth_state.dart';
import 'package:claep/features/auth/models/user_model.dart';
import 'package:claep/features/groups/controllers/groups_provider.dart';
import 'package:claep/features/groups/models/group_model.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/shared/services/api_client.dart';

import '../../../helpers/fake_auth_notifier.dart';
import '../../../helpers/mock_strapi_client.mocks.dart';
import '../../../helpers/test_tenant.dart';

class _LoggedInAuthNotifier extends FakeAuthNotifier {
  _LoggedInAuthNotifier(super.sessionManager, super.ref, User user) {
    state = AuthState(jwt: 'jwt', user: user, isInitialized: true);
  }
}

class _StubGroupsNotifier extends GroupsListNotifier {
  /// Counts constructions, i.e. how often the groups list was initialized.
  static int created = 0;

  _StubGroupsNotifier(super.controller, List<Group> groups)
      : super(onlyMine: true, useUserAuth: true) {
    created++;
    state = AsyncValue.data(groups);
  }

  @override
  Future<void> refresh() async {}
}

User _user({required bool isCLAEPAdmin}) => User(
      id: 1,
      documentId: 'user-1',
      nickname: 'tester',
      email: 'test@example.com',
      firstname: 'Test',
      lastname: 'User',
      registerDate: DateTime(2024),
      isCLAEPAdmin: isCLAEPAdmin,
    );

final _adminGroup = Group(
  id: 1,
  documentId: 'group-1',
  name: 'Sport',
  description: '',
  reviewStatus: GroupReviewStatus.approved,
  createdAt: DateTime(2024),
  admins: const [
    GroupUserSummary(id: 1, documentId: 'user-1', nickname: 'tester'),
  ],
);

ProviderContainer _container({
  required bool isCLAEPAdmin,
  required Set<TenantFeature> features,
}) {
  final container = ProviderContainer(
    overrides: [
      featuresOverride(features),
      strapiClientProvider.overrideWithValue(MockStrapiClient()),
      authProvider.overrideWith(
        (ref) => _LoggedInAuthNotifier(
          ref.read(sessionManagerProvider),
          ref,
          _user(isCLAEPAdmin: isCLAEPAdmin),
        ),
      ),
      myGroupsProvider.overrideWith(
        (ref) => _StubGroupsNotifier(
          ref.read(groupsControllerProvider),
          [_adminGroup],
        ),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  setUp(() => _StubGroupsNotifier.created = 0);

  group('groups an', () {
    test('Gruppenadmin darf Inhalte erstellen und sieht seine Gruppe', () {
      final container = _container(
        isCLAEPAdmin: false,
        features: {TenantFeature.news, TenantFeature.groups},
      );

      expect(container.read(canCreateScopedContentProvider), isTrue);
      expect(
        container.read(scopeOptionsProvider).map((o) => o.groupDocumentId),
        ['group-1'],
      );
    });
  });

  group('groups aus', () {
    test('Gruppenadmin darf keine Inhalte mehr erstellen', () {
      final container =
          _container(isCLAEPAdmin: false, features: {TenantFeature.news});

      expect(container.read(canCreateScopedContentProvider), isFalse);
    });

    test('CLÄP-Admin erstellt nur noch global', () {
      final container =
          _container(isCLAEPAdmin: true, features: {TenantFeature.news});

      expect(container.read(canCreateScopedContentProvider), isTrue);
      final options = container.read(scopeOptionsProvider);
      expect(options, hasLength(1));
      expect(options.single.isGlobal, isTrue);
    });

    test('Scope-Optionen sind sofort bereit, ohne Gruppen zu laden', () {
      final container =
          _container(isCLAEPAdmin: true, features: {TenantFeature.news});

      expect(container.read(scopeOptionsReadyProvider), isTrue);
      expect(_StubGroupsNotifier.created, 0);
    });
  });
}
