import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/features/auth/controllers/auth_provider.dart';
import 'package:claep/features/tenant/controllers/tenant_provider.dart';

/// Stand-in user id of the demo guest in demo data: simulated survey votes,
/// demo surveys and demo events. Only used to *show* the guest's choices;
/// all inputs are locked for the demo guest, so it never reaches a request.
const int kDemoGuestUserId = -1;

/// True when nobody is logged in to the demo Gemeinde. The demo guest sees
/// the member view read-only. The only place that reads `isDemo` for the
/// guest view; see docs/decisions/demomode/2026-10-12-gast-sicht.md.
final demoGuestProvider = Provider<bool>((ref) {
  final isDemo = ref.watch(currentTenantProvider)?.isDemo ?? false;
  if (!isDemo) return false;
  return !ref.watch(authProvider.select((auth) => auth.isAuthenticated));
});

/// True when the overview pages show the member view instead of the
/// logged-out pages: logged in, or demo guest.
final showsMemberViewProvider = Provider<bool>((ref) {
  return ref.watch(authProvider.select((auth) => auth.isAuthenticated)) ||
      ref.watch(demoGuestProvider);
});
