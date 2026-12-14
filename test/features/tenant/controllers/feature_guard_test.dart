import 'package:auto_route/auto_route.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:claep/features/tenant/controllers/feature_guard.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';

@GenerateNiceMocks([MockSpec<NavigationResolver>(), MockSpec<StackRouter>()])
import 'feature_guard_test.mocks.dart';

void main() {
  test('Bereich an: Navigation geht weiter', () {
    final resolver = MockNavigationResolver();
    var homeCalls = 0;

    FeatureGuard(
      TenantFeature.news,
      (feature) => feature == TenantFeature.news,
      () => homeCalls++,
    ).onNavigation(resolver, MockStackRouter());

    verify(resolver.next(true)).called(1);
    expect(homeCalls, 0);
  });

  test('Bereich aus: Navigation bricht ab und springt auf Home', () {
    final resolver = MockNavigationResolver();
    var homeCalls = 0;

    FeatureGuard(
      TenantFeature.groups,
      (feature) => feature == TenantFeature.news,
      () => homeCalls++,
    ).onNavigation(resolver, MockStackRouter());

    verify(resolver.next(false)).called(1);
    expect(homeCalls, 1);
  });
}
