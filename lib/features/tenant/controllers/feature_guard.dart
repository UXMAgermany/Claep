import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';

/// Keeps routes of an area the Gemeinde doesn't use out of reach — also for
/// deep links and notification taps — and silently sends the user Home.
class FeatureGuard extends AutoRouteGuard {
  FeatureGuard(this._feature, this._isEnabled, this._goHome);

  final TenantFeature _feature;
  final bool Function(TenantFeature feature) _isEnabled;
  final VoidCallback _goHome;

  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    if (_isEnabled(_feature)) {
      resolver.next(true);
    } else {
      resolver.next(false);
      _goHome();
    }
  }
}
