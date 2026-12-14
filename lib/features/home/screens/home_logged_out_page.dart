import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/features/auth/widgets/welcome_header_large.dart';
import 'package:claep/features/events/controllers/events_provider.dart';
import 'package:claep/features/home/controllers/home_selectors.dart';
import 'package:claep/features/home/widgets/home_section.dart';
import 'package:claep/features/news/controllers/news_provider.dart';
import 'package:claep/features/news/widgets/news_card.dart';
import 'package:claep/features/shorts/controllers/shorts_provider.dart';
import 'package:claep/features/surveys/controllers/surveys_provider.dart';
import 'package:claep/features/surveys/widgets/survey_card.dart';
import 'package:claep/features/tenant/controllers/tenant_features_provider.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/router/controllers/app_router.gr.dart';
import 'package:claep/router/models/navigation_entry.dart';
import 'package:claep/router/screens/main_page.dart';
import 'package:claep/shared/controllers/connectivity_provider.dart';
import 'package:claep/shared/controllers/scroll_controller_provider.dart';
import 'package:claep/shared/extensions/padding_extension.dart';
import 'package:claep/shared/utils/date_format_helper.dart';
import 'package:claep/shared/widgets/empty_state.dart';
import 'package:claep/shared/widgets/event_card_wrapper.dart';
import 'package:claep/shared/widgets/login_required_dialog.dart';
import 'package:claep/shared/widgets/shorts_preview_section.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';

@RoutePage()
class HomeLoggedOutPage extends ConsumerStatefulWidget {
  const HomeLoggedOutPage({super.key});

  @override
  ConsumerState<HomeLoggedOutPage> createState() => _HomeLoggedOutPageState();
}

class _HomeLoggedOutPageState extends ConsumerState<HomeLoggedOutPage> {
  final ScrollController _scrollController = ScrollController();
  bool _isRegistered = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref
            .read(scrollControllerProvider.notifier)
            .registerController(
              tabIndexOf(NavigationElement.home),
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
              tabIndexOf(NavigationElement.home),
              _scrollController,
            );
      } catch (_) {
        // Widget already disposed, skip unregistration
      }
    }
    _scrollController.dispose();
    super.dispose();
  }

  void _showLogin() => LoginRequiredDialog.show(
    context,
    message: 'Melde dich an und entdecke alle unsere Inhalte!',
  );

  /// Routes any tap on the card to the login dialog. ExcludeSemantics hides the
  /// card's inner buttons (Vote/Teilnahme/Merken): they are pointer-absorbed and
  /// would otherwise be announced as actionable but do nothing. [label] names
  /// the resulting single button for screen readers.
  Widget _loginGate(Widget child, {required String label}) {
    return Semantics(
      button: true,
      label: label,
      onTap: _showLogin,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _showLogin,
          child: AbsorbPointer(child: child),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final features = ref.watch(tenantFeaturesProvider);
    final newsOn = features.isEnabled(TenantFeature.news);
    final shortsOn = features.isEnabled(TenantFeature.shorts);
    final eventsOn = features.isEnabled(TenantFeature.events);
    final surveysOn = features.isEnabled(TenantFeature.surveys);

    if (ref.watch(showsMemberViewProvider)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.router.replaceAll([const HomeOverviewRoute()]);
        }
      });
    }

    return RefreshIndicator(
      onRefresh: () async {
        await runRefresh(ref, () async {
          await Future.wait([
            if (newsOn)
              ref.read(newsListProvider.notifier).fetchInitial(silent: false),
            if (shortsOn) ref.read(shortsListProvider.notifier).refresh(),
            if (eventsOn)
              ref.read(eventsListProvider.notifier).fetchInitial(silent: false),
            if (surveysOn)
              ref
                  .read(surveysListProvider.notifier)
                  .fetchInitial(silent: false),
          ]);
        });
      },
      child: ListView(
        controller: _scrollController,
        children: [
          const WelcomeHeaderLarge(),
          const SizedBox(height: 16),
          if (!hasHomeContent(features))
            const EmptyState().withPaddingX(16),
          if (shortsOn)
            ShortsPreviewSection(
              onShortTap: (_) => _showLogin(),
            ).withPaddingX(16),
          if (newsOn) _buildNewsSection(),
          if (eventsOn) _buildEventsSection(),
          if (surveysOn) _buildSurveysSection(),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildNewsSection() {
    return HomeSection(
      title: 'News',
      items: ref.watch(newsListProvider),
      select: latestNews,
      seeAllLabel: 'Alle News',
      onSeeAll: _showLogin,
      itemBuilder: (entry) => Padding(
        padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
        child: RepaintBoundary(
          child: NewsCard(
            header: entry.title,
            subhead: entry.subTitle,
            date: DateFormatHelper.formatDate(entry.createdAt),
            author: entry.author,
            imageUrl: entry.imageUrl,
            category: entry.category,
            scopeGroupName: entry.scopeGroupName,
            onTap: _showLogin,
          ),
        ),
      ),
    );
  }

  Widget _buildEventsSection() {
    return HomeSection(
      title: 'Events',
      items: ref.watch(eventsListProvider),
      select: upcomingEvents,
      seeAllLabel: 'Alle Events',
      onSeeAll: _showLogin,
      itemBuilder: (event) => Padding(
        padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
        child: _loginGate(
          EventCardWrapper(event: event, onTap: _showLogin),
          label: event.title,
        ),
      ),
    );
  }

  Widget _buildSurveysSection() {
    return HomeSection(
      title: 'Umfragen',
      items: ref.watch(surveysListProvider),
      select: latestSurveys,
      seeAllLabel: 'Alle Umfragen',
      onSeeAll: _showLogin,
      itemBuilder: (survey) => Padding(
        padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
        child: _loginGate(
          SurveyCard(
            surveyEntry: survey,
            userId: null,
            isCLAEPAdmin: false,
          ),
          label: survey.title,
        ),
      ),
    );
  }
}
