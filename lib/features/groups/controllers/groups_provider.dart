import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:claep/features/auth/controllers/auth_provider.dart';
import 'package:claep/features/groups/controllers/groups_controller.dart';
import 'package:claep/features/groups/models/group_model.dart';
import 'package:claep/features/groups/models/scope_option.dart';
import 'package:claep/features/tenant/controllers/tenant_features_provider.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/shared/services/api_client.dart';

final groupsControllerProvider = Provider<GroupsController>((ref) {
  final client = ref.watch(strapiClientProvider);
  return GroupsController(client);
});

class GroupsListNotifier extends StateNotifier<AsyncValue<List<Group>>> {
  GroupsListNotifier(
    this._controller, {
    required this.onlyMine,
    required this.useUserAuth,
  }) : super(const AsyncValue.loading()) {
    refresh();
  }

  final GroupsController _controller;
  final bool onlyMine;
  final bool useUserAuth;

  Future<void> refresh() async {
    // `onlyMine` returns 401 server-side without a login (ctx.unauthorized in
    // jup-cms group.ts), so show an empty list instead of asking.
    if (onlyMine && !useUserAuth) {
      state = const AsyncValue.data([]);
      return;
    }
    state = const AsyncValue.loading();
    try {
      final groups = await _controller.fetchGroups(
        onlyMine: onlyMine,
        useUserAuth: useUserAuth,
      );
      state = AsyncValue.data(groups);
    } catch (e, st) {
      debugPrint(
        'Groups list refresh failed (onlyMine=$onlyMine, useUserAuth=$useUserAuth): $e\n$st',
      );
      state = AsyncValue.error(e, st);
    }
  }

  /// Replace a single group in-place without re-fetching. Tolerates a running
  /// refresh as long as data has been loaded once.
  void upsert(Group updated) {
    final list = state.asData?.value;
    if (list == null) return;
    final idx = list.indexWhere((g) => g.documentId == updated.documentId);
    state = AsyncValue.data(
      idx == -1
          ? [updated, ...list]
          : (List<Group>.from(list)..[idx] = updated),
    );
  }

  void removeById(String documentId) {
    final list = state.asData?.value;
    if (list == null) return;
    state = AsyncValue.data(
      list.where((g) => g.documentId != documentId).toList(),
    );
  }
}

/// All approved groups. Uses User-Auth when logged in so the backend can
/// populate the requester's own `pendingRequests` entry.
final allGroupsProvider =
    StateNotifierProvider<GroupsListNotifier, AsyncValue<List<Group>>>((ref) {
  return GroupsListNotifier(
    ref.watch(groupsControllerProvider),
    onlyMine: false,
    useUserAuth: ref.watch(authProvider.select((s) => s.isAuthenticated)),
  );
});

/// Approved groups the current user belongs to + own pending groups.
final myGroupsProvider =
    StateNotifierProvider<GroupsListNotifier, AsyncValue<List<Group>>>((ref) {
  return GroupsListNotifier(
    ref.watch(groupsControllerProvider),
    onlyMine: true,
    useUserAuth: ref.watch(authProvider.select((s) => s.isAuthenticated)),
  );
});

/// Invalidate the detail provider and reload both lists after a group
/// mutation. Shared by the edit sheets so the sequence lives in one place.
Future<void> refreshGroupProviders(WidgetRef ref, String documentId) async {
  ref.invalidate(groupDetailProvider(documentId));
  await ref.read(myGroupsProvider.notifier).refresh();
  await ref.read(allGroupsProvider.notifier).refresh();
}

final groupDetailProvider = FutureProvider.autoDispose.family<Group, String>((
  ref,
  documentId,
) async {
  final controller = ref.watch(groupsControllerProvider);
  final isAuthenticated = ref.watch(authProvider.select((s) => s.isAuthenticated));
  return controller.fetchGroupById(documentId, useUserAuth: isAuthenticated);
});

/// Whether the current user may create a new group. Non-admins need
/// `canCreateGroup` AND must not already be admin of any group
/// (one-group-per-user rule). Backend stays source of truth (atomic create 403).
final canUserCreateGroupProvider = Provider<bool>((ref) {
  final user = ref.watch(authProvider).user;
  if (user == null) return false;
  if (user.isCLAEPAdmin) return true;
  if (!user.canCreateGroup) return false;
  final userDocumentId = user.documentId;
  if (userDocumentId == null) return false;
  return ref.watch(myGroupsProvider).maybeWhen(
        data: (groups) => !groups.any((g) => g.isAdmin(userDocumentId)),
        orElse: () => false,
      );
});

/// Groups for the „Gruppe ▾" filter of the feature overviews. JUZ admins
/// (moderation override) get the discovery list plus their own hidden groups
/// (discovery omits those). Normal users get „Meine Gruppen" unchanged.
final groupFilterOptionsProvider = Provider<List<Group>>((ref) {
  final isCLAEPAdmin = ref.watch(authProvider).user?.isCLAEPAdmin ?? false;
  final myGroups = ref
      .watch(myGroupsProvider)
      .maybeWhen(data: (g) => g, orElse: () => const <Group>[]);
  if (!isCLAEPAdmin) return myGroups;

  final allGroups = ref
      .watch(allGroupsProvider)
      .maybeWhen(data: (g) => g, orElse: () => const <Group>[]);
  final knownIds = allGroups.map((g) => g.documentId).toSet();
  return [
    ...allGroups,
    ...myGroups.where((g) => g.isHidden && !knownIds.contains(g.documentId)),
  ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
});

final myAdminGroupsProvider = Provider<List<Group>>((ref) {
  final user = ref.watch(authProvider).user;
  final docId = user?.documentId;
  if (docId == null) return const [];
  return ref.watch(myGroupsProvider).maybeWhen(
        data: (groups) => groups.where((g) => g.isAdmin(docId)).toList(),
        orElse: () => const [],
      );
});

/// Whether the user may create News/Events/Surveys: JUZ admins or admins of
/// at least one group. Without the groups area only JUZ admins create.
/// Backend stays source of truth (atomic create 403).
final canCreateScopedContentProvider = Provider<bool>((ref) {
  final user = ref.watch(authProvider).user;
  if (user == null) return false;
  if (user.isCLAEPAdmin) return true;
  if (!ref.watch(tenantFeaturesProvider).isEnabled(TenantFeature.groups)) {
    return false;
  }
  return ref.watch(myAdminGroupsProvider).isNotEmpty;
});

/// Options for stepper step 1 „Für wen erstellst du …?". Without the groups
/// area only „Alle" remains, so the stepper skips the step.
final scopeOptionsProvider = Provider<List<ScopeOption>>((ref) {
  final user = ref.watch(authProvider).user;
  if (user == null) return const [];
  final groupsOn =
      ref.watch(tenantFeaturesProvider).isEnabled(TenantFeature.groups);
  final adminGroups =
      groupsOn ? ref.watch(myAdminGroupsProvider) : const <Group>[];
  return [
    if (user.isCLAEPAdmin) const GlobalScopeOption(),
    ...adminGroups.map(GroupScopeOption.new),
  ];
});

/// Whether [scopeOptionsProvider] is final. The create wizards wait for it
/// before deciding on the scope step; without groups nothing has to load.
final scopeOptionsReadyProvider = Provider<bool>((ref) {
  if (!ref.watch(tenantFeaturesProvider).isEnabled(TenantFeature.groups)) {
    return true;
  }
  return ref.watch(myGroupsProvider).hasValue;
});
