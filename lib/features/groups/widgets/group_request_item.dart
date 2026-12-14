import 'package:flutter/material.dart';
import 'package:claep/features/groups/models/group_model.dart';
import 'package:claep/shared/extensions/padding_extension.dart';
import 'package:claep/shared/utils/avatar_helper.dart';
import 'package:claep/shared/widgets/text.dart';

/// Join-request row in the members tab. `isCurrentUser` adds a „ (Ich)" suffix
/// — e.g. when a JUZ admin sees their own request in the list.
class GroupRequestItem extends StatelessWidget {
  final GroupUserSummary requester;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;
  final bool isBusy;
  final bool isCurrentUser;

  /// When `true`, **no** divider is rendered below the item.
  final bool isLast;

  const GroupRequestItem({
    super.key,
    required this.requester,
    this.onApprove,
    this.onReject,
    this.isBusy = false,
    this.isCurrentUser = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final realName = requester.realName;
    final displayName =
        isCurrentUser ? '${requester.nickname} (Ich)' : requester.nickname;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: ClipOval(
                  child: AvatarHelper.buildAvatar(
                    localAvatarId: requester.localAvatarId,
                    cmsAvatarUrl: requester.avatarPath,
                    brightness: Theme.of(context).brightness,
                    size: 40,
                  ),
                ),
              ).withPaddingRight(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TitleMedium(text: displayName),
                    if (realName != null) ...[
                      const SizedBox(height: 2),
                      BodySmall(text: realName, color: colors.onSurfaceVariant),
                    ],
                  ],
                ),
              ),
              IconButton.filled(
                tooltip: isBusy
                    ? 'Anfrage wird verarbeitet…'
                    : (isCurrentUser
                        ? 'Eigene Beitrittsanfrage ablehnen'
                        : 'Anfrage von ${requester.nickname} ablehnen'),
                onPressed: isBusy ? null : onReject,
                icon: isBusy
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colors.onPrimary,
                        ),
                      )
                    : const Icon(Icons.close),
                style: IconButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                tooltip: isBusy
                    ? 'Anfrage wird verarbeitet…'
                    : (isCurrentUser
                        ? 'Eigene Beitrittsanfrage annehmen'
                        : 'Anfrage von ${requester.nickname} annehmen'),
                onPressed: isBusy ? null : onApprove,
                icon: isBusy
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colors.onPrimary,
                        ),
                      )
                    : const Icon(Icons.check),
                style: IconButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Divider(height: 1),
          ),
      ],
    );
  }
}
