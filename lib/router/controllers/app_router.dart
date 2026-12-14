import 'package:auto_route/auto_route.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/features/auth/controllers/auth_guard.dart';
import 'package:claep/features/auth/controllers/content_create_guard.dart';
import 'package:claep/features/events/controllers/events_auth_guard.dart';
import 'package:claep/features/home/controllers/home_auth_guard.dart';
import 'package:claep/features/news/controllers/news_auth_guard.dart';
import 'package:claep/features/surveys/controllers/surveys_auth_guard.dart';
import 'package:claep/features/tenant/controllers/feature_guard.dart';
import 'package:claep/features/tenant/controllers/tenant_features_provider.dart';
import 'package:claep/features/tenant/controllers/tenant_guard.dart';
import 'package:claep/features/tenant/controllers/tenant_provider.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/shared/controllers/shared_prefs_provider.dart';
import 'package:claep/router/controllers/app_router.gr.dart';

@AutoRouterConfig()
class AppRouter extends RootStackRouter {
  final SharedPreferenceProvider sharedPreferenceProvider;
  final WidgetRef ref;
  late final TenantGuard _tenantGuard;
  late final AuthGuard _authGuard;
  late final ContentCreateGuard _contentCreateGuard;
  late final HomeAuthGuard _homeAuthGuard;
  late final NewsAuthGuard _newsAuthGuard;
  late final EventsAuthGuard _eventsAuthGuard;
  late final SurveysAuthGuard _surveysAuthGuard;
  late final FeatureGuard _newsFeature;
  late final FeatureGuard _shortsFeature;
  late final FeatureGuard _eventsFeature;
  late final FeatureGuard _surveysFeature;
  late final FeatureGuard _achievementsFeature;
  late final FeatureGuard _groupsFeature;

  AppRouter({
    required this.sharedPreferenceProvider,
    super.navigatorKey,
    required this.ref,
  }) {
    _tenantGuard = TenantGuard(() => ref.read(currentTenantProvider) != null);
    _authGuard = AuthGuard(ref);
    _contentCreateGuard = ContentCreateGuard(ref);
    _homeAuthGuard = HomeAuthGuard(ref);
    _newsAuthGuard = NewsAuthGuard(ref);
    _eventsAuthGuard = EventsAuthGuard(ref);
    _surveysAuthGuard = SurveysAuthGuard(ref);
    FeatureGuard featureGuard(TenantFeature feature) => FeatureGuard(
          feature,
          (f) => ref.read(tenantFeaturesProvider).isEnabled(f),
          () => navigate(const HomeNavigationRoute()),
        );
    _newsFeature = featureGuard(TenantFeature.news);
    _shortsFeature = featureGuard(TenantFeature.shorts);
    _eventsFeature = featureGuard(TenantFeature.events);
    _surveysFeature = featureGuard(TenantFeature.surveys);
    _achievementsFeature = featureGuard(TenantFeature.achievements);
    _groupsFeature = featureGuard(TenantFeature.groups);
  }


  @override
  RouteType get defaultRouteType => const RouteType.cupertino();

  @override
  List<AutoRoute> get routes => [
        AutoRoute(page: TenantSelectionRoute.page),
        AutoRoute(page: MissingTenantRoute.page),
        AutoRoute(page: TenantSuggestionRoute.page),
        AutoRoute(page: ContactRequestRoute.page),
        // Standalone route for handling deep link notifications
        AutoRoute(
          page: NotificationDetailHandlerRoute.page,
          guards: [_tenantGuard],
        ),
        // Auth flow as top-level routes — overlay MainPage full-screen
        AutoRoute(page: LoginRoute.page, guards: [_tenantGuard]),
        AutoRoute(page: RegisterRoute.page, guards: [_tenantGuard]),
        AutoRoute(page: RegisterSuccessRoute.page),
        AutoRoute(page: VerificationRoute.page),
        // Static content routes at top level — reachable from auth flow and profile tab
        AutoRoute(page: CodeOfConductRoute.page),
        AutoRoute(page: PrivacyRoute.page),
        AutoRoute(page: ImprintRoute.page),
        AutoRoute(page: TermsRoute.page),
        AutoRoute(
          page: MainRoute.page,
          initial: true,
          guards: [_tenantGuard],
          children: [
            AutoRoute(
              page: HomeNavigationRoute.page,
              children: [
                AutoRoute(page: HomeLoggedOutRoute.page),
                AutoRoute(
                  page: HomeOverviewRoute.page,
                  initial: true,
                  guards: [_homeAuthGuard],
                ),
                // Detail routes pushed from the Home previews (news/event
                // cards, shorts) — open in the Home stack so Back returns Home.
                AutoRoute(
                  page: NewsDetailRoute.page,
                  guards: [_newsFeature],
                ),
                AutoRoute(
                  page: EventDetailRoute.page,
                  guards: [_eventsFeature],
                ),
                AutoRoute(
                  page: ShortsFeedRoute.page,
                  guards: [_shortsFeature],
                ),
              ],
            ),
            AutoRoute(
              page: NewsNavigationRoute.page,
              children: [
                AutoRoute(
                  page: NewsLoggedOutRoute.page,
                  guards: [_newsFeature],
                ),
                AutoRoute(
                  page: NewsOverviewRoute.page,
                  initial: true,
                  guards: [_newsFeature, _newsAuthGuard],
                ),
                AutoRoute(
                  page: NewsDetailRoute.page,
                  guards: [_newsFeature],
                ),
                AutoRoute(
                  page: ShortsFeedRoute.page,
                  guards: [_shortsFeature],
                ),
                AutoRoute(
                  page: NewsCreateRoute.page,
                  guards: [_newsFeature, _authGuard, _contentCreateGuard],
                ),
              ],
            ),
            AutoRoute(
              page: EventsNavigationRoute.page,
              children: [
                AutoRoute(
                  page: EventsOverviewRoute.page,
                  initial: true,
                  guards: [_eventsFeature, _eventsAuthGuard],
                ),
                AutoRoute(
                  page: EventsLoggedOutRoute.page,
                  guards: [_eventsFeature],
                ),
                AutoRoute(
                  page: EventDetailRoute.page,
                  guards: [_eventsFeature],
                ),
                AutoRoute(
                  page: EventCreateRoute.page,
                  guards: [_eventsFeature, _authGuard, _contentCreateGuard],
                ),
              ],
            ),
            AutoRoute(
              page: SurveysNavigationRoute.page,
              children: [
                AutoRoute(
                  page: SurveysLoggedOutRoute.page,
                  guards: [_surveysFeature],
                ),
                AutoRoute(
                  page: SurveysOverviewRoute.page,
                  initial: true,
                  guards: [_surveysFeature, _surveysAuthGuard],
                ),
                AutoRoute(
                  page: SurveyCreateRoute.page,
                  guards: [_surveysFeature, _authGuard, _contentCreateGuard],
                ),
              ],
            ),
            AutoRoute(
              page: AchievementsNavigationRoute.page,
              children: [
                // No auth guard: the screens are visible when logged out
                // (locked/„0 von 7"), gating happens in-screen via a login card.
                AutoRoute(
                  page: AchievementsLandingRoute.page,
                  initial: true,
                  guards: [_achievementsFeature],
                ),
                AutoRoute(
                  page: BadgesRoute.page,
                  guards: [_achievementsFeature],
                ),
                AutoRoute(
                  page: BadgeDetailRoute.page,
                  guards: [_achievementsFeature],
                ),
                AutoRoute(
                  page: LeaderboardsRoute.page,
                  guards: [_achievementsFeature],
                ),
                AutoRoute(
                  page: QrScannerRoute.page,
                  guards: [_achievementsFeature],
                ),
              ],
            ),
            AutoRoute(
              page: GroupsNavigationRoute.page,
              children: [
                AutoRoute(
                  page: GroupsOverviewRoute.page,
                  initial: true,
                  guards: [_groupsFeature],
                ),
                AutoRoute(
                  page: GroupDetailRoute.page,
                  guards: [_groupsFeature],
                ),
                AutoRoute(
                  page: GroupSettingsRoute.page,
                  guards: [_groupsFeature, _authGuard],
                ),
                AutoRoute(
                  page: GroupCreateRoute.page,
                  guards: [_groupsFeature, _authGuard],
                ),
                AutoRoute(
                  page: GroupEditRoute.page,
                  guards: [_groupsFeature, _authGuard],
                ),
              ],
            ),
            AutoRoute(
              page: ProfileNavigationRoute.page,
              children: [
                AutoRoute(page: AuthRoute.page),
                AutoRoute(
                  page: ProfileRoute.page,
                  initial: true,
                  guards: [_authGuard],
                ),
                AutoRoute(page: ProfileSettingsRoute.page),
                AutoRoute(
                  page: ProfileSettingsUserRoute.page,
                  guards: [_authGuard],
                ),
                AutoRoute(
                  page: ProfileSettingsDesignRoute.page,
                  guards: [_authGuard],
                ),
                AutoRoute(
                  page: ProfileSettingsThemeRoute.page,
                  guards: [_authGuard],
                ),
                AutoRoute(
                  page: ProfileSettingsBackgroundRoute.page,
                  guards: [_authGuard],
                ),
                AutoRoute(page: ProfileSettingsServiceRoute.page),
                AutoRoute(page: ProfileSettingsReportRoute.page),
                AutoRoute(page: ProfileSettingsAddressRoute.page),
                AutoRoute(page: ProfileSettingsAboutRoute.page),
                AutoRoute(
                  page: ProfileSettingsNotificationsRoute.page,
                  guards: [_authGuard],
                ),
              ],
            ),
            AutoRoute(
              page: HelpNavigationRoute.page,
              children: [AutoRoute(page: HelpRoute.page, initial: true)],
            ),
          ],
        ),
      ];
}
