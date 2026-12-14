import 'package:flutter/foundation.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';

/// The areas the current Gemeinde uses. Value equality, so dependents of
/// `tenantFeaturesProvider` only rebuild when the set really changes.
@immutable
class TenantFeatures {
  const TenantFeatures(this._enabled);

  final Set<TenantFeature> _enabled;

  bool isEnabled(TenantFeature feature) => _enabled.contains(feature);

  bool isEnabledAny(Iterable<TenantFeature> features) =>
      features.any(isEnabled);

  /// Areas enabled here but missing in [next].
  Set<TenantFeature> removedIn(TenantFeatures next) =>
      _enabled.difference(next._enabled);

  @override
  bool operator ==(Object other) =>
      other is TenantFeatures && setEquals(other._enabled, _enabled);

  @override
  int get hashCode => Object.hashAllUnordered(_enabled);
}
