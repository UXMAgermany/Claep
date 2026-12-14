import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/features/tenant/controllers/tenant_provider.dart';
import 'package:claep/features/achievements/controllers/achievement_check.dart';
import 'package:claep/features/auth/controllers/auth_provider.dart';
import 'package:claep/features/events/controllers/events_provider.dart';
import 'package:claep/features/events/data/demo_events.dart';
import 'package:claep/features/events/models/event_model.dart';
import 'package:claep/features/events/widgets/event_bookmark_button.dart';
import 'package:claep/features/events/widgets/event_content_blocks.dart';
import 'package:claep/features/events/widgets/event_participation_button.dart';
import 'package:claep/router/controllers/app_router.gr.dart';
import 'package:claep/shared/extensions/padding_extension.dart';
import 'package:claep/shared/extensions/snackbar_extension.dart';
import 'package:claep/shared/services/deep_link_service.dart';
import 'package:claep/shared/services/error_handler.dart';
import 'package:claep/shared/services/share_service.dart';
import 'package:claep/shared/utils/date_format_helper.dart';
import 'package:claep/shared/utils/view_count_formatter.dart';
import 'package:claep/shared/widgets/comment_section.dart';
import 'package:claep/shared/widgets/detail_page_sliver_app_bar.dart';
import 'package:claep/shared/widgets/event_card_wrapper.dart';
import 'package:claep/shared/widgets/group_scope_meta.dart';
import 'package:claep/shared/widgets/login_required_dialog.dart';
import 'package:claep/shared/widgets/page_backdrop.dart';
import 'package:claep/shared/widgets/text.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';

@RoutePage()
class EventDetailPage extends ConsumerStatefulWidget {
  final EventEntry eventEntry;

  const EventDetailPage({super.key, required this.eventEntry});

  @override
  ConsumerState<EventDetailPage> createState() => _EventDetailPageState();
}

class _EventDetailPageState extends ConsumerState<EventDetailPage> {
  final ScrollController _scrollController = ScrollController();
  final DeepLinkService _deepLinkService = DeepLinkService();
  late int _displayViewCount;
  bool _viewCounted = false;

  @override
  void initState() {
    super.initState();
    _displayViewCount = widget.eventEntry.viewCount;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _viewCounted) return;
      // incrementViewCount needs useUserAuth; when logged out the call fails
      // server-side, so skip the optimistic local increment too.
      if (!ref.read(authProvider).isAuthenticated) return;
      _viewCounted = true;
      setState(() {
        _displayViewCount++;
      });
      ref
          .read(eventsControllerProvider)
          .incrementViewCount(widget.eventEntry.documentId);
      ref
          .read(eventsListProvider.notifier)
          .incrementViewCount(widget.eventEntry.documentId);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final showsMemberView = ref.watch(showsMemberViewProvider);
    final currentUser = authState.user;
    final userId = currentUser?.id.toString();
    final isCLAEPAdmin = currentUser?.isCLAEPAdmin ?? false;
    final brightness = Theme.of(context).brightness;
    bool isDarkMode = brightness == Brightness.dark;

    final isBookmarked = ref
        .watch(bookmarkedEventIdsProvider)
        .contains(widget.eventEntry.id);

    final eventParticipationState = ref.watch(
      eventParticipationProvider(widget.eventEntry.documentId),
    );
    // The list entry has no comments; the full event is loaded on open.
    final (event: currentEvent, :isLoadingDetails) = resolveDetailEvent(
      listEntry: widget.eventEntry,
      actionResult: eventParticipationState.value,
      loaded: isDemoEventId(widget.eventEntry.documentId)
          ? null
          : ref.watch(eventDetailProvider(widget.eventEntry.documentId)),
    );
    final viewerId = ref.watch(participationViewerIdProvider);
    final isParticipating =
        viewerId != null && currentEvent.isUserParticipating(viewerId);

    final eventsAsyncValue = ref.watch(eventsListProvider);

    onBookmarkTap() async {
      if (!authState.isAuthenticated) {
        LoginRequiredDialog.show(
          context,
          message: 'Melde dich an und entdecke alle unsere Inhalte!',
        );
        return;
      }
      try {
        await ref
            .read(authProvider.notifier)
            .toggleEventBookmark(widget.eventEntry.id);
      } catch (e) {
        if (context.mounted) {
          context.showAppSnackbar(ErrorHandler.parseError(e));
        }
      }
    }

    onParticipateToggle() async {
      if (userId == null) return;
      try {
        await ref
            .read(
              eventParticipationProvider(widget.eventEntry.documentId).notifier,
            )
            .toggleParticipation(
              userId: userId,
              isCurrentlyParticipating: isParticipating,
            );
        ref.invalidate(participatingEventsProvider);

        final updatedEvent = ref
            .read(eventParticipationProvider(widget.eventEntry.documentId))
            .value;
        if (updatedEvent != null) {
          ref.read(eventsListProvider.notifier).updateEventInList(updatedEvent);
        }

        // isParticipating is the state BEFORE the toggle — false = just joined,
        // the only case that counts for "Erlebnishungrig".
        if (!isParticipating && context.mounted) {
          await runAchievementCheck(context, ref,
              keys: ['allgemein.erlebnishungrig']);
        }
      } catch (e) {
        if (context.mounted) {
          context.showAppSnackbar(ErrorHandler.parseError(e));
        }
      }
    }

    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: PageBackdrop()),
          CustomScrollView(
            controller: _scrollController,
            slivers: [
              DetailPageSliverAppBar(
                imageUrl: widget.eventEntry.imageUrl,
                placeholderAssetPath: widget.eventEntry.getPlaceholderBanner(
                  isDarkMode,
                ),
                isDarkMode: isDarkMode,
                heroTag: 'detail-hero-event-${widget.eventEntry.documentId}',
                onBackPressed: () => context.router.maybePop(),
                onSharePressed: () => ShareService().shareDeepLink(
                  context: context,
                  deepLink: _deepLinkService.generateEventLink(
                    widget.eventEntry.documentId,
                    tenantSlug: ref.read(currentTenantProvider)?.slug,
                  ),
                  title: widget.eventEntry.title,
                  contentTypeLabel: 'Event',
                ),
              ),

              SliverToBoxAdapter(
                child: Column(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainer,
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Chip(
                                label: LabelLarge(
                                  text: widget.eventEntry.getCategoryName(),
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                backgroundColor: Theme.of(
                                  context,
                                ).colorScheme.surfaceContainer,
                                side: BorderSide(
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                              EventBookmarkButton(
                                isBookmarked: isBookmarked,
                                onTap: onBookmarkTap,
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          TitleMedium(text: widget.eventEntry.title),
                          SizedBox(height: 8),
                          if (widget.eventEntry.subTitle != null)
                            BodyMedium(
                              text: widget.eventEntry.subTitle!,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ).withPaddingBottom(8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              if (!widget.eventEntry.isPast)
                                EventParticipationButton(
                                  isParticipating: isParticipating,
                                  onTap: onParticipateToggle,
                                  isLoading: eventParticipationState.isLoading,
                                  isSignupClosed: currentEvent.isSignupClosed &&
                                      !isParticipating,
                                ),
                              Row(
                                children: [
                                  BodySmall(
                                    text: widget.eventEntry.isPast
                                        ? "${currentEvent.participantCount} ${currentEvent.participantCount == 1 ? 'war' : 'waren'} dabei"
                                        : "${currentEvent.participantCount} ${currentEvent.participantCount == 1 ? 'ist' : 'sind'} dabei",
                                  ),
                                  SizedBox(width: 4),
                                  Icon(
                                    currentEvent.participantCount == 0
                                        ? Icons.sentiment_neutral
                                        : Icons.tag_faces,
                                    size: 12,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 4),

                    Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainer,
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.event,
                                size: 12,
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 4),
                              BodySmall(
                                text: DateFormatHelper.formatDateTime(
                                  widget.eventEntry.startTime,
                                ),
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                              if (widget.eventEntry.isRepeating()) ...[
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.autorenew,
                                  size: 12,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(
                                Icons.location_on,
                                size: 12,
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: BodySmall(
                                  text: widget.eventEntry.location,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          GroupScopeMeta(
                            groupName: widget.eventEntry.scopeGroupName,
                            topSpacing: 8,
                          ),
                          if (isCLAEPAdmin) ...[
                            const SizedBox(height: 8),
                            Semantics(
                              label:
                                  '${formatViewCount(_displayViewCount)}, nur für Administratoren sichtbar',
                              child: ExcludeSemantics(
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.visibility,
                                      size: 12,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 4),
                                    BodySmall(
                                      text: formatViewCount(_displayViewCount),
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(height: 4),

                    EventContentBlocks(
                      blocks: widget.eventEntry.contentBlocks,
                      heroTagPrefix:
                          'detail-content-event-${widget.eventEntry.documentId}',
                    ),
                    SizedBox(height: 4),

                    CommentSection(
                      documentId: currentEvent.documentId,
                      comments: currentEvent.comments,
                      isLoading: isLoadingDetails,
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.surfaceContainer,
                      onSubmitComment:
                          (documentId, text, userId, currentComments) async {
                        final controller = ref.read(eventsControllerProvider);
                        final updatedEvent = await controller.addComment(
                          documentId,
                          text,
                          userId,
                          currentComments,
                        );
                        ref
                            .read(eventsListProvider.notifier)
                            .updateEventInList(updatedEvent);
                        ref
                            .read(
                              eventParticipationProvider(documentId).notifier,
                            )
                            .updateEvent(updatedEvent);
                        if (context.mounted) {
                          await runAchievementCheck(context, ref,
                              keys: ['allgemein.wortgewandt']);
                        }
                      },
                      onDeleteComment:
                          (documentId, commentId, currentComments) async {
                        final controller = ref.read(eventsControllerProvider);
                        final updatedEvent = await controller.deleteComment(
                          documentId,
                          commentId,
                        );
                        ref
                            .read(eventsListProvider.notifier)
                            .updateEventInList(updatedEvent);
                        ref
                            .read(eventParticipationProvider(documentId).notifier)
                            .updateEvent(updatedEvent);
                      },
                    ),
                    SizedBox(height: 16),

                    eventsAsyncValue.when(
                      data: (allEvents) {
                        final otherEvents = allEvents
                            .where((e) => e.documentId != currentEvent.documentId)
                            .take(3)
                            .toList();

                        if (otherEvents.isEmpty) {
                          return SizedBox.shrink();
                        }

                        return Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surfaceContainer,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TitleLargeEmphasized(text: "Weitere Events"),
                              SizedBox(height: 16),
                              ...otherEvents.map((event) {
                                return EventCardWrapper(
                                  event: event,
                                  padding: const EdgeInsets.only(bottom: 8),
                                  onTap: () {
                                    if (!showsMemberView) {
                                      LoginRequiredDialog.show(
                                        context,
                                        message:
                                            'Melde dich an und entdecke alle unsere Inhalte!',
                                      );
                                      return;
                                    }
                                    context.router.push(
                                      EventDetailRoute(eventEntry: event),
                                    );
                                  },
                                );
                              }),
                            ],
                          ).withPaddingX(16),
                        );
                      },
                      loading: () => SizedBox.shrink(),
                      error: (error, stack) => SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
