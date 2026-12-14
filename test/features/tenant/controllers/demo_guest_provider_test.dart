import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/auth/controllers/auth_provider.dart';
import 'package:claep/features/auth/models/auth_state.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';
import 'package:claep/features/tenant/controllers/tenant_provider.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';

import '../../../helpers/fake_auth_notifier.dart';
import '../../../helpers/test_tenant.dart';

ProviderContainer _container({
  required TenantConfig? tenant,
  required bool loggedIn,
}) {
  final container = ProviderContainer(
    overrides: [
      currentTenantProvider.overrideWithBuild((ref, notifier) => tenant),
      authProvider.overrideWith((ref) {
        final notifier =
            FakeAuthNotifier(ref.read(sessionManagerProvider), ref);
        if (loggedIn) notifier.state = const AuthState(jwt: 'jwt');
        return notifier;
      }),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('Demo-Tenant ausgeloggt: Gast, sieht die Mitglieder-Sicht', () {
    final c = _container(tenant: testDemoTenant, loggedIn: false);
    expect(c.read(demoGuestProvider), isTrue);
    expect(c.read(showsMemberViewProvider), isTrue);
  });

  test('Demo-Tenant eingeloggt: kein Gast, sieht die Mitglieder-Sicht', () {
    final c = _container(tenant: testDemoTenant, loggedIn: true);
    expect(c.read(demoGuestProvider), isFalse);
    expect(c.read(showsMemberViewProvider), isTrue);
  });

  test('echte Gemeinde ausgeloggt: kein Gast, ausgeloggte Sicht', () {
    final c = _container(tenant: testTenant, loggedIn: false);
    expect(c.read(demoGuestProvider), isFalse);
    expect(c.read(showsMemberViewProvider), isFalse);
  });

  test('echte Gemeinde eingeloggt: Mitglieder-Sicht', () {
    final c = _container(tenant: testTenant, loggedIn: true);
    expect(c.read(demoGuestProvider), isFalse);
    expect(c.read(showsMemberViewProvider), isTrue);
  });

  test('ohne Tenant: kein Gast', () {
    final c = _container(tenant: null, loggedIn: false);
    expect(c.read(demoGuestProvider), isFalse);
    expect(c.read(showsMemberViewProvider), isFalse);
  });
}
