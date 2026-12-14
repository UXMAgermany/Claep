import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/features/events/controllers/events_provider.dart';
import 'package:claep/features/groups/controllers/groups_controller.dart';
import 'package:claep/features/groups/controllers/groups_provider.dart';
import 'package:claep/features/groups/models/group_model.dart';
import 'package:claep/features/news/controllers/news_provider.dart';
import 'package:claep/features/surveys/controllers/surveys_provider.dart';
import 'package:claep/features/tenant/controllers/tenant_features_provider.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/shared/controllers/group_filter_provider.dart';

/// Coordinates membership mutations for one group. Each mutation pipes the
/// fresh server-side group into both list providers + the detail provider, so
/// the UI updates without an extra fetch. Holds no own state; errors propagate.
class GroupMembershipNotifier {
  GroupMembershipNotifier(this._controller, this._ref, this.documentId);

  final GroupsController _controller;
  final Ref _ref;
  final String documentId;

  static const _areaFeatures = {
    'news': TenantFeature.news,
    'events': TenantFeature.events,
    'surveys': TenantFeature.surveys,
  };

  Future<void> _run(Future<Group> Function() action) async {
    try {
      final updated = await action();
      _ref.read(allGroupsProvider.notifier).upsert(updated);
      _ref.read(myGroupsProvider.notifier).upsert(updated);
      // Bust the detail provider so the next read returns fresh data.
      _ref.invalidate(groupDetailProvider(documentId));
    } catch (e) {
      // Server-state may have advanced (e.g. request accepted after a stale
      // snapshot) — resync both lists. Fire-and-forget: snackbar fires now.
      _ref.read(allGroupsProvider.notifier).refresh();
      _ref.read(myGroupsProvider.notifier).refresh();
      rethrow;
    }
  }

  Future<void> requestJoin() => _run(() => _controller.requestJoin(documentId));
  Future<void> cancelRequest() =>
      _run(() => _controller.cancelRequest(documentId));

  Future<void> leave() async {
    await _run(() => _controller.leave(documentId));
    _onOwnMembershipEnded();
  }

  /// After leaving, the user loses visibility of group content, so the lists
  /// must refetch. A feature filter still pointing at the left group is reset
  /// to „Alle", else a dead group ID stays in prefs (permanently empty list).
  void _onOwnMembershipEnded() {
    // Reading a list notifier creates it and starts loading, so areas the
    // Gemeinde has disabled are skipped entirely.
    final features = _ref.read(tenantFeaturesProvider);
    final enabled = {
      for (final entry in _areaFeatures.entries)
        if (features.isEnabled(entry.value)) entry.key,
    };
    for (final feature in enabled) {
      if (_ref.read(groupFilterProvider(feature)) == documentId) {
        _ref.read(groupFilterProvider(feature).notifier).set(null);
      }
    }
    // Refetch directly on the notifiers instead of relying on the filter
    // providers' page listeners — those only fire on mounted screens.
    if (enabled.contains('news')) {
      _ref
          .read(newsListProvider.notifier)
          .setGroupFilter(
            groupDocumentId: _ref.read(groupFilterProvider('news')),
          );
    }
    if (enabled.contains('events')) {
      _ref
          .read(eventsListProvider.notifier)
          .setGroupFilter(
            groupDocumentId: _ref.read(groupFilterProvider('events')),
          );
    }
    if (enabled.contains('surveys')) {
      _ref
          .read(surveysListProvider.notifier)
          .setGroupFilter(
            groupDocumentId: _ref.read(groupFilterProvider('surveys')),
          );
    }
  }

  Future<void> approve(String userDocumentId) =>
      _run(() => _controller.approveRequest(documentId, userDocumentId));
  Future<void> reject(String userDocumentId) =>
      _run(() => _controller.rejectRequest(documentId, userDocumentId));
  Future<void> removeMember(String userDocumentId) =>
      _run(() => _controller.removeMember(documentId, userDocumentId));
  Future<void> promote(String userDocumentId) =>
      _run(() => _controller.promote(documentId, userDocumentId));
  Future<void> demote(String userDocumentId) =>
      _run(() => _controller.demote(documentId, userDocumentId));
}

final groupMembershipProvider =
    Provider.family<GroupMembershipNotifier, String>((ref, documentId) {
      return GroupMembershipNotifier(
        ref.watch(groupsControllerProvider),
        ref,
        documentId,
      );
    });
