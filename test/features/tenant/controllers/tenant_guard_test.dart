import 'package:auto_route/auto_route.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:claep/features/tenant/controllers/tenant_guard.dart';
import 'package:claep/router/controllers/app_router.gr.dart';

@GenerateNiceMocks([MockSpec<NavigationResolver>(), MockSpec<StackRouter>()])
import 'tenant_guard_test.mocks.dart';

void main() {
  test('mit Tenant geht die Navigation weiter', () {
    final resolver = MockNavigationResolver();

    TenantGuard(() => true).onNavigation(resolver, MockStackRouter());

    verify(resolver.next(true)).called(1);
    verifyNever(resolver.redirectUntil(any));
  });

  test('ohne Tenant leitet der Guard zur Auswahl', () {
    final resolver = MockNavigationResolver();

    TenantGuard(() => false).onNavigation(resolver, MockStackRouter());

    verify(resolver.redirectUntil(argThat(isA<TenantSelectionRoute>())))
        .called(1);
    verifyNever(resolver.next(any));
  });
}
