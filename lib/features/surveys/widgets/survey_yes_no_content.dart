import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:claep/features/surveys/models/survey_model.dart';
import 'package:claep/features/surveys/widgets/survey_view_count.dart';
import 'package:claep/shared/extensions/padding_extension.dart';
import 'package:claep/shared/widgets/group_scope_meta.dart';
import 'package:claep/shared/widgets/new_badge.dart';
import 'package:claep/shared/widgets/text.dart';
import 'package:claep/shared/widgets/demo_locked.dart';

class SurveyYesNoContent extends StatelessWidget {
  final SurveyEntry surveyEntry;
  final SurveyStatus status;
  final bool hasVoted;
  final bool showResults;
  final bool isNew;
  final bool isCLAEPAdmin;
  final bool? optimisticVote;
  final int? userId;
  final VoidCallback? onVoteYes;
  final VoidCallback? onVoteNo;

  const SurveyYesNoContent({
    super.key,
    required this.surveyEntry,
    required this.status,
    required this.hasVoted,
    required this.showResults,
    required this.isNew,
    this.isCLAEPAdmin = false,
    this.optimisticVote,
    this.userId,
    this.onVoteYes,
    this.onVoteNo,
  });

  @override
  Widget build(BuildContext context) {
    final userVotedYes = optimisticVote == true ||
        (surveyEntry.yesVoters?.contains(userId) ?? false);
    final userVotedNo = optimisticVote == false ||
        (surveyEntry.noVoters?.contains(userId) ?? false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(context),
        if (surveyEntry.subTitle != null)
          BodyMedium(
            text: surveyEntry.subTitle!,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ).withPaddingTop(4),
        GroupScopeMeta(groupName: surveyEntry.scopeGroupName, topSpacing: 4),
        if (isCLAEPAdmin)
          SurveyViewCount(viewCount: surveyEntry.viewCount).withPaddingTop(4),
        const SizedBox(height: 16),
        _buildVoteButtons(context, userVotedYes, userVotedNo),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: InlineNewBadgeTitle(
            text: surveyEntry.title,
            isNew: isNew,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.schedule,
              size: 12,
              color: status == SurveyStatus.expired
                  ? Theme.of(context).colorScheme.error
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 4),
            BodySmall(
              text: surveyEntry.getTimeRemaining(),
              color: status == SurveyStatus.expired
                  ? Theme.of(context).colorScheme.error
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildVoteButtons(
    BuildContext context,
    bool userVotedYes,
    bool userVotedNo,
  ) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildVoteButton(
              context,
              assetPath: 'assets/icons/yes.svg',
              label: 'Jäp',
              isSelected: hasVoted && userVotedYes,
              onTap: onVoteYes,
            ),
            const SizedBox(width: 16),
            _buildVoteButton(
              context,
              assetPath: 'assets/icons/no.svg',
              label: 'Nö',
              isSelected: hasVoted && userVotedNo,
              onTap: onVoteNo,
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (showResults)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildVoteCount(
                context,
                count: surveyEntry.yesVoteCount,
                isBold:
                    surveyEntry.yesVoteCount >= surveyEntry.noVoteCount,
              ),
              const SizedBox(width: 16),
              _buildVoteCount(
                context,
                count: surveyEntry.noVoteCount,
                isBold:
                    surveyEntry.noVoteCount > surveyEntry.yesVoteCount,
              ),
            ],
          ).withPaddingTop(4),
      ],
    );
  }

  /// Ungewählt: grauer Kreis. Gewählt: Squircle im Marken-Blau.
  Widget _buildVoteButton(
    BuildContext context, {
    required String assetPath,
    required String label,
    required bool isSelected,
    required VoidCallback? onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final borderRadius = isSelected
        ? BorderRadius.circular(16)
        : BorderRadius.circular(100);

    return DemoLocked(
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius,
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: isSelected
                ? colorScheme.primaryFixed
                : colorScheme.surfaceContainer,
            borderRadius: borderRadius,
          ),
          child: Center(
            child: SvgPicture.asset(
              assetPath,
              width: 39,
              colorFilter: ColorFilter.mode(
                // `primaryFixed` ist in beiden Farbmodi identisch, die Glyphe
                // deshalb ebenfalls: Weiß darauf erreicht 4,53:1.
                isSelected ? Colors.white : colorScheme.onSurface,
                BlendMode.srcIn,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVoteCount(
    BuildContext context, {
    required int count,
    required bool isBold,
  }) {
    return SizedBox(
      width: 56,
      child: Center(
        child: BodyMedium(
          text: '$count ${count == 1 ? 'Vote' : 'Votes'}',
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}
