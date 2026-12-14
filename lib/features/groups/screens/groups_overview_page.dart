import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/features/achievements/controllers/achievement_check.dart';
import 'package:claep/features/auth/controllers/auth_provider.dart';
import 'package:claep/features/groups/controllers/group_membership_provider.dart';
import 'package:claep/features/groups/controllers/groups_provider.dart';
import 'package:claep/features/groups/models/group_model.dart';
import 'package:claep/features/groups/widgets/group_card.dart';
import 'package:claep/router/controllers/app_router.gr.dart';
import 'package:claep/shared/extensions/padding_extension.dart';
import 'package:claep/shared/extensions/snackbar_extension.dart';
import 'package:claep/shared/models/app_exception.dart';
import 'package:claep/shared/services/error_handler.dart';
import 'package:claep/shared/widgets/connection_error_widget.dart';
import 'package:claep/shared/widgets/empty_state.dart';
import 'package:claep/shared/widgets/login_required_dialog.dart';
import 'package:claep/shared/widgets/pop_ups.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';
import 'package:claep/shared/widgets/demo_locked.dart';

@RoutePage()
class GroupsOverviewPage extends ConsumerStatefulWidget {
  const GroupsOverviewPage({super.key});

  @override
  ConsumerState<GroupsOverviewPage> createState() => _GroupsOverviewPageState();
}

class _GroupsOverviewPageState extends ConsumerState<GroupsOverviewPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isAuthenticated = authState.isAuthenticated;
    final isDemoGuest = ref.watch(demoGuestProvider);
    final userDocumentId = authState.user?.documentId;

    final myGroupsAsync = isAuthenticated ? ref.watch(myGroupsProvider) : null;
    final allGroupsAsync = ref.watch(allGroupsProvider);

    // Members (incl. admins) already appear under "Meine Gruppen"; drop them
    // from "Alle Gruppen" to avoid duplicates. Open join requests stay visible.
    final visibleAllGroups = (isAuthenticated && userDocumentId != null)
        ? allGroupsAsync.whenData(
            (groups) =>
                groups.where((g) => !g.isMember(userDocumentId)).toList(),
          )
        : allGroupsAsync;
    final hasGroupsBeforeFilter = allGroupsAsync.maybeWhen(
      data: (groups) => groups.isNotEmpty,
      orElse: () => false,
    );
    final canCreateGroup = ref.watch(canUserCreateGroupProvider);

    return Column(
      children: [
        TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Meine Gruppen'),
            Tab(text: 'Alle Gruppen'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              if (isAuthenticated)
                _buildList(
                  context,
                  myGroupsAsync!,
                  userDocumentId,
                  isAuth: true,
                  isDemoGuest: isDemoGuest,
                  onRefresh: () =>
                      ref.read(myGroupsProvider.notifier).refresh(),
                  emptyMessage: canCreateGroup
                      ? 'Du bist noch in keiner Gruppe. Tritt einer Gruppe bei oder gründe eine eigene.'
                      : 'Tritt einer Gruppe bei, um sie hier zu sehen.',
                )
              else
                _LoggedOutMyGroupsEmpty(isDemoGuest: isDemoGuest),
              _buildList(
                context,
                visibleAllGroups,
                userDocumentId,
                isAuth: isAuthenticated,
                isDemoGuest: isDemoGuest,
                onRefresh: () => ref.read(allGroupsProvider.notifier).refresh(),
                emptyMessage: hasGroupsBeforeFilter
                    ? 'Du bist bereits in allen Gruppen Mitglied.'
                    : canCreateGroup
                    ? 'Es gibt noch keine freigegebenen Gruppen. Sei die erste Person und gründe eine!'
                    : 'Es gibt noch keine freigegebenen Gruppen.',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildList(
    BuildContext context,
    AsyncValue<List<Group>> async,
    String? userDocumentId, {
    required bool isAuth,
    required bool isDemoGuest,
    required Future<void> Function() onRefresh,
    required String emptyMessage,
  }) {
    return async.when(
      data: (groups) {
        return RefreshIndicator(
          onRefresh: onRefresh,
          child: groups.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    const SizedBox(height: 32),
                    EmptyState(
                      title: 'Ganz schön leer hier!',
                      message: emptyMessage,
                    ).withPaddingX(16),
                  ],
                )
              : ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 48),
                  itemCount: groups.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final group = groups[index];
                    final action = _actionFor(
                      group,
                      userDocumentId,
                      isAuth: isAuth,
                      isDemoGuest: isDemoGuest,
                    );
                    final isDemo = action == GroupCardAction.demo;
                    final isLoggedOut = action == GroupCardAction.loggedOut;
                    return GroupCard(
                      group: group,
                      action: action,
                      onTap: isLoggedOut
                          ? () => LoginRequiredDialog.show(
                              context,
                              message:
                                  'Melde dich an und entdecke alle unsere Inhalte!',
                            )
                          : () => context.router.push(
                              GroupDetailRoute(documentId: group.documentId),
                            ),
                      onActionTap: isDemo
                          ? () => showDemoNotice(context)
                          : isLoggedOut
                          ? () => LoginRequiredDialog.show(
                              context,
                              message:
                                  'Melde dich an und entdecke alle unsere Inhalte!',
                            )
                          : (action == GroupCardAction.join
                                ? () => _joinRequestAction(group)
                                : null),
                    );
                  },
                ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: ConnectionErrorWidget(
          errorMessage: ErrorHandler.parseError(error),
          onRetry: onRefresh,
        ),
      ),
    );
  }

  // Must match the backend text in jup-cms group.ts (requestJoin,
  // alreadyPending branch); otherwise the dialog falls back to the snackbar.
  static const _joinRequestAlreadyOpenMessage =
      'Deine Beitrittsanfrage ist bereits offen.';

  Future<void> _joinRequestAction(Group group) async {
    try {
      await ref.read(groupMembershipProvider(group.documentId)).requestJoin();
      if (!mounted) return;
      _showJoinSuccessSnackbar(group.documentId);
      await runAchievementCheck(context, ref,
          keys: ['special.dazugehoerig']);
    } catch (e) {
      if (!mounted) return;
      _handleMembershipError(e);
    }
  }

  void _handleMembershipError(Object error) {
    final msg = error is AppException
        ? error.message
        : 'Aktion fehlgeschlagen.';
    if (msg == _joinRequestAlreadyOpenMessage) {
      _showPendingRequestDialog();
      return;
    }
    context.showAppSnackbar(msg);
  }

  void _showJoinSuccessSnackbar(String groupDocumentId) {
    context.showAppSnackbar(
      'Beitrittsanfrage gesendet',
      behavior: SnackBarBehavior.floating,
      action: SnackBarAction(
        label: 'Rückgängig',
        onPressed: () =>
            ref.read(groupMembershipProvider(groupDocumentId)).cancelRequest(),
      ),
    );
  }

  Future<void> _showPendingRequestDialog() async {
    await showTextPopUpDialog(
      title: 'Deine Beitrittsanfrage wird aktuell noch geprüft.',
      description:
          'Du bekommst eine E-Mail, sobald deine Anfrage angenommen oder abgelehnt wurde.',
      actions: (dialogCtx) => [
        TextButton(
          onPressed: () => Navigator.of(dialogCtx).pop(),
          child: const Text('Schließen'),
        ),
      ],
    );
  }

  GroupCardAction _actionFor(
    Group group,
    String? userDocumentId, {
    required bool isAuth,
    required bool isDemoGuest,
  }) {
    if (isDemoGuest) return GroupCardAction.demo;
    if (!isAuth) return GroupCardAction.loggedOut;
    if (userDocumentId == null) return GroupCardAction.loggedOut;
    if (group.reviewStatus == GroupReviewStatus.pending) {
      return GroupCardAction.pending;
    }
    if (group.isAdmin(userDocumentId)) return GroupCardAction.admin;
    if (group.isMember(userDocumentId)) return GroupCardAction.member;
    if (group.hasPendingRequest(userDocumentId)) {
      return GroupCardAction.requestSent;
    }
    return GroupCardAction.join;
  }
}

class _LoggedOutMyGroupsEmpty extends StatelessWidget {
  const _LoggedOutMyGroupsEmpty({required this.isDemoGuest});

  final bool isDemoGuest;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(48, 32, 48, 16),
      children: [
        MergeSemantics(
          child: EmptyState(
            title: 'Ganz schön leer hier!',
            message: isDemoGuest
                ? 'In der Demo kannst du keinen Gruppen beitreten. Hier findest du später deine Gruppen.'
                : 'Melde dich an, um einer Gruppe beizutreten.',
          ),
        ),
      ],
    );
  }
}
