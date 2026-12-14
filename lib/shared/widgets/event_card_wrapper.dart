import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/features/auth/controllers/auth_provider.dart';
import 'package:claep/features/events/controllers/events_provider.dart';
import 'package:claep/features/events/models/event_model.dart';
import 'package:claep/features/events/widgets/event_card.dart';
import 'package:claep/shared/extensions/snackbar_extension.dart';
import 'package:claep/shared/services/error_handler.dart';
import 'package:claep/shared/widgets/login_required_dialog.dart';

class EventCardWrapper extends ConsumerWidget {
  final EventEntry event;
  final VoidCallback onTap;
  final bool isFullWidth;
  final EdgeInsets? padding;
  final bool isNew;

  const EventCardWrapper({
    super.key,
    required this.event,
    required this.onTap,
    this.isFullWidth = true,
    this.padding,
    this.isNew = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final currentUser = authState.user;
    final userId = currentUser?.id.toString();

    final viewerId = ref.watch(participationViewerIdProvider);
    final isEventParticipating =
        viewerId != null && event.isUserParticipating(viewerId);
    final participationState = ref.watch(
      eventParticipationProvider(event.documentId),
    );

    final card = EventCard(
      event: event,
      isFullWidth: isFullWidth,
      isNew: isNew,
      isBookmarked: ref.watch(bookmarkedEventIdsProvider).contains(event.id),
      isParticipating: isEventParticipating,
      isParticipationLoading: participationState.isLoading,
      isPast: event.isPast,
      isCLAEPAdmin: currentUser?.isCLAEPAdmin ?? false,
      onBookmarkTap: () async {
        if (!authState.isAuthenticated) {
          LoginRequiredDialog.show(
            context,
            message: 'Melde dich an und entdecke alle unsere Inhalte!',
          );
          return;
        }
        try {
          await ref.read(authProvider.notifier).toggleEventBookmark(event.id);
        } catch (e) {
          if (context.mounted) {
            context.showAppSnackbar(ErrorHandler.parseError(e));
          }
        }
      },
      onParticipateToggle: () async {
        if (userId == null) return;
        try {
          await ref
              .read(eventParticipationProvider(event.documentId).notifier)
              .toggleParticipation(
                userId: userId,
                isCurrentlyParticipating: isEventParticipating,
              );
          ref.invalidate(participatingEventsProvider);

          final updatedEvent = ref
              .read(eventParticipationProvider(event.documentId))
              .value;
          if (updatedEvent != null) {
            ref
                .read(eventsListProvider.notifier)
                .updateEventInList(updatedEvent);
          }
        } catch (e) {
          if (context.mounted) {
            context.showAppSnackbar(ErrorHandler.parseError(e));
          }
        }
      },
      onTap: onTap,
    );

    return RepaintBoundary(
      child: padding != null ? Padding(padding: padding!, child: card) : card,
    );
  }
}
