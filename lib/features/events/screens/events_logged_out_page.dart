import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/features/auth/widgets/welcome_header.dart';
import 'package:claep/features/events/controllers/events_provider.dart';
import 'package:claep/features/events/widgets/event_card.dart';
import 'package:claep/router/controllers/app_router.gr.dart';
import 'package:claep/router/models/navigation_entry.dart';
import 'package:claep/router/screens/main_page.dart';
import 'package:claep/shared/controllers/scroll_controller_provider.dart';
import 'package:claep/shared/extensions/padding_extension.dart';
import 'package:claep/shared/widgets/connection_error_widget.dart';
import 'package:claep/shared/widgets/empty_state.dart';
import 'package:claep/shared/widgets/event_card_wrapper.dart';
import 'package:claep/shared/widgets/login_required_dialog.dart';
import 'package:claep/shared/widgets/text.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';

@RoutePage()
class EventsLoggedOutPage extends ConsumerStatefulWidget {
  const EventsLoggedOutPage({super.key});

  @override
  ConsumerState<EventsLoggedOutPage> createState() =>
      _EventsLoggedOutPageState();
}

class _EventsLoggedOutPageState extends ConsumerState<EventsLoggedOutPage> {
  final ScrollController _scrollController = ScrollController();
  bool _isRegistered = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref
            .read(scrollControllerProvider.notifier)
            .registerController(
              tabIndexOf(NavigationElement.events),
              _scrollController,
            );
        _isRegistered = true;
      }
    });
  }

  @override
  void dispose() {
    if (_isRegistered) {
      try {
        ref
            .read(scrollControllerProvider.notifier)
            .unregisterController(
              tabIndexOf(NavigationElement.events),
              _scrollController,
            );
      } catch (_) {
        // Widget already disposed, skip unregistration
      }
    }
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.9) {
      ref.read(eventsListProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final eventsAsyncValue = ref.watch(eventsListProvider);

    if (ref.watch(showsMemberViewProvider)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.router.replaceAll([const EventsOverviewRoute()]);
      });
    }

    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(eventsListProvider.notifier).refresh();
      },
      child: eventsAsyncValue.when(
        data: (eventsList) {
          // eventsListProvider already delivers future (ASC) then past (DESC);
          // no inline sort needed.
          final sortedEvents = eventsList;

          final popularEvents = sortedEvents
              .where((event) => event.participantCount >= 5 && !event.isPast)
              .take(3)
              .toList();

          final notifier = ref.read(eventsListProvider.notifier);
          final isLoadingMore = notifier.isLoadingMore;
          final hasMore = notifier.hasMore;

          return CustomScrollView(
            controller: _scrollController,
            slivers: [
              const SliverToBoxAdapter(child: WelcomeHeader()),

              if (popularEvents.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: HeadlineSmallEmphasized(text: "Beliebt"),
                      ).withPadding(16, 24, 16, 0),
                      const SizedBox(height: 12),
                      // 424 fits the tallest compact card: one-line title,
                      // subtitle and the group line.
                      SizedBox(
                        height: 424,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: popularEvents.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(width: 12),
                          itemBuilder: (context, index) {
                            final event = popularEvents[index];
                            return EventCardWrapper(
                              event: event,
                              isFullWidth: false,
                              onTap: () {
                                LoginRequiredDialog.show(
                                  context,
                                  message:
                                      'Melde dich an und entdecke alle unsere Inhalte!',
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              SliverToBoxAdapter(
                child: Semantics(
                  header: true,
                  child: HeadlineSmallEmphasized(text: "Alle"),
                ).withPadding(16, 24, 8, 12),
              ),

              if (sortedEvents.isEmpty)
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverToBoxAdapter(
                    child: EmptyState(
                      title: "Ganz schön leer hier!",
                      message:
                          "Hier ist noch nichts los. Schau später nochmal rein, um die neuesten Beiträge und Infos zu sehen!",
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      if (index == sortedEvents.length) {
                        if (!hasMore) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.all(32),
                          child: Center(
                            child: isLoadingMore
                                ? const CircularProgressIndicator()
                                : const SizedBox.shrink(),
                          ),
                        );
                      }

                      final event = sortedEvents[index];
                      return EventCard(
                        event: event,
                        isFullWidth: true,
                        isDisabled: false,
                        isPast: event.isPast,
                        onTap: () {
                          LoginRequiredDialog.show(
                            context,
                            message:
                                'Melde dich an und entdecke alle unsere Inhalte!',
                          );
                        },
                      ).withPaddingBottom(8);
                    }, childCount: sortedEvents.length + (hasMore ? 1 : 0)),
                  ),
                ),

              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          );
        },
        loading: () => CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(child: WelcomeHeader()),
            const SliverToBoxAdapter(
              child: SizedBox(
                height: 200,
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
          ],
        ),
        error: (error, stack) => CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(child: WelcomeHeader()),
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: ConnectionErrorWidget(
                  errorMessage: error.toString(),
                  onRetry: () => ref.invalidate(eventsListProvider),
                ).withPadding(16, 32, 16, 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
