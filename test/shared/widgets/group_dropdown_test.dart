import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/auth/controllers/auth_provider.dart';
import 'package:claep/features/groups/controllers/groups_provider.dart';
import 'package:claep/features/groups/models/group_model.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/shared/services/api_client.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';
import 'package:claep/shared/widgets/demo_locked.dart';
import 'package:claep/shared/widgets/group_dropdown.dart';

import '../../helpers/fake_auth_notifier.dart';
import '../../helpers/mock_strapi_client.mocks.dart';
import '../../helpers/test_tenant.dart';

/// Stub für [myGroupsProvider]: liefert die Gruppen direkt als Daten, ohne
/// `refresh()` (und damit ohne Netzwerk-/Plattform-Call) auszuführen.
class _StubGroupsNotifier extends GroupsListNotifier {
  _StubGroupsNotifier(super.controller, List<Group> groups)
      : super(onlyMine: true, useUserAuth: false) {
    state = AsyncValue.data(groups);
  }

  @override
  Future<void> refresh() async {}
}

Group _group(String name) => Group(
      id: name.hashCode,
      documentId: 'doc-$name',
      name: name,
      description: '',
      reviewStatus: GroupReviewStatus.approved,
      createdAt: DateTime(2024),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'zeigt Gruppen, aber keinen "Nur globale"-Eintrag mehr',
    (tester) async {
      final groups = [_group('Sport-Gruppe'), _group('Kultur-Gruppe')];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            featuresOverride({TenantFeature.groups}),
            demoGuestProvider.overrideWithValue(false),
            strapiClientProvider.overrideWithValue(MockStrapiClient()),
            authProvider.overrideWith(
              (ref) => FakeAuthNotifier(ref.read(sessionManagerProvider), ref),
            ),
            myGroupsProvider.overrideWith(
              (ref) => _StubGroupsNotifier(
                ref.read(groupsControllerProvider),
                groups,
              ),
            ),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: GroupDropdown(featureKey: 'events'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Menü öffnen.
      await tester.tap(find.byType(FilterChip));
      await tester.pumpAndSettle();

      // Die entfernte Option darf nicht mehr auftauchen …
      expect(find.text('Nur globale'), findsNothing);
      // … die Gruppen selbst aber weiterhin.
      expect(find.text('Sport-Gruppe'), findsOneWidget);
      expect(find.text('Kultur-Gruppe'), findsOneWidget);
    },
  );

  testWidgets('ist unsichtbar, wenn Gruppen aus sind', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [featuresOverride({TenantFeature.news})],
        child: const MaterialApp(
          home: Scaffold(body: GroupDropdown(featureKey: 'news')),
        ),
      ),
    );

    expect(find.byType(FilterChip), findsNothing);
  });

  testWidgets(
    'Demo-Gast: Chip gesperrt, lädt keine eigenen Gruppen',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            featuresOverride({TenantFeature.groups}),
            demoGuestProvider.overrideWithValue(true),
            // Without a JWT this list would fail; the guest must not load it.
            myGroupsProvider.overrideWith(
              (ref) => throw StateError('myGroupsProvider must not load'),
            ),
          ],
          child: const MaterialApp(
            home: Scaffold(body: GroupDropdown(featureKey: 'news')),
          ),
        ),
      );

      expect(find.text('Gruppe'), findsOneWidget);
      await tester.tap(find.text('Gruppe'));
      await tester.pumpAndSettle();
      expect(find.text(kDemoNotice), findsOneWidget);
    },
  );
}
