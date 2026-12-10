import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/features/achievements/controllers/scan_handler.dart';
import 'package:claep/features/achievements/controllers/scan_launcher.dart';
import 'package:claep/features/auth/controllers/auth_provider.dart';
import 'package:claep/features/tenant/controllers/link_tenant_decision.dart';
import 'package:claep/features/tenant/controllers/tenant_provider.dart';
import 'package:claep/features/tenant/controllers/tenant_switch_service.dart';
import 'package:claep/features/tenant/controllers/tenant_features_provider.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/firebase_options.dart';
import 'package:claep/router/controllers/app_router.dart';
import 'package:claep/router/controllers/app_router.gr.dart';
import 'package:claep/router/controllers/shorts_route.dart';
import 'package:claep/shared/controllers/notification_provider.dart';
import 'package:claep/shared/controllers/shared_prefs_provider.dart';
import 'package:claep/features/tenant/controllers/tenant_theme_provider.dart';
import 'package:claep/shared/controllers/theme_provider.dart';
import 'package:claep/shared/extensions/snackbar_extension.dart';
import 'package:claep/shared/models/notification_model.dart';
import 'package:claep/shared/services/deep_link_service.dart';
import 'package:claep/shared/services/matomo_route_observer.dart';
import 'package:claep/shared/services/matomo_service.dart';
import 'package:claep/shared/utils/env_config.dart';
import 'package:claep/shared/widgets/app_restart_scope.dart';
import 'package:claep/shared/widgets/login_required_dialog.dart';
import 'package:claep/shared/widgets/pop_ups.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player_media_kit/video_player_media_kit.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';
import 'package:claep/shared/widgets/demo_locked.dart';

/// Replaced on every app restart (see [AppRestartScope]) so the new
/// navigator never inherits the state of the old one.
GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

final sharedPreferenceProviderGlobal = Provider<SharedPreferenceProvider>(
  (ref) => throw UnimplementedError(),
);

Future<void> main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();

  // Initialize media_kit as video_player backend for iOS (fixes audio issues)
  // Only on real devices - simulator doesn't support hardware video decoding
  if (Platform.isIOS) {
    final deviceInfo = DeviceInfoPlugin();
    final iosInfo = await deviceInfo.iosInfo;
    if (iosInfo.isPhysicalDevice) {
      VideoPlayerMediaKit.ensureInitialized(iOS: true);
    }
  }

  // Preserve native splash screen until auth is initialized
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // Load .env file for local development. Must run before any feature flag is
  // read. In production builds with --dart-define, this file won't exist and
  // that's OK.
  await dotenv.load(fileName: ".env", isOptional: true);

  // Initialize Firebase
  if (EnvConfig.useFirebase) {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } catch (e) {
      // Continue anyway - some features won't work but app should still launch
      debugPrint(
        '[Firebase] initializeApp failed although USE_FIREBASE is on — push '
        'notifications will not work. On Android this usually means the build '
        'was made with USE_FIREBASE=false, so the google-services resources '
        'are missing from the APK. Error: $e',
      );
    }
  }

  final SharedPreferencesWithCache preferences =
      await SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(),
  );

  final sharedPreferenceProvider = SharedPreferenceProvider(preferences);

  // Initialize Matomo tracking
  try {
    await MatomoService().initialize();
  } catch (e) {
    debugPrint('Failed to initialize Matomo: $e');
  }

  runApp(
    AppRestartScope(
      onRestart: () => navigatorKey = GlobalKey<NavigatorState>(),
      builder: (context, notice) => ProviderScope(
        overrides: [
          sharedPreferenceProviderGlobal.overrideWithValue(
            sharedPreferenceProvider,
          ),
          tenantNoticeProvider.overrideWithValue(notice),
        ],
        child: const ClaepApp(),
      ),
    ),
  );
}

class ClaepApp extends ConsumerStatefulWidget {
  const ClaepApp({super.key});

  @override
  ConsumerState<ClaepApp> createState() => _ClaepAppState();
}

class _ClaepAppState extends ConsumerState<ClaepApp> {
  late final AppRouter _appRouter;
  late final RouterDelegate<Object> _delegate;
  late final RouteInformationParser<Object> _parser;
  final DeepLinkService _deepLinkService = DeepLinkService();
  bool _choosingTenantFromLink = false;
  bool _splashRemoved = false;

  @override
  void initState() {
    super.initState();
    _appRouter = AppRouter(
      sharedPreferenceProvider: ref.read(sharedPreferenceProviderGlobal),
      navigatorKey: navigatorKey,
      ref: ref,
    );
    _delegate = _appRouter.delegate(
      navigatorObservers: () => [MatomoRouteObserver()],
    );
    _parser = _appRouter.defaultRouteParser();

    // Initialize notification service
    _initializeNotifications();

    // Start right away with the stored tenant; take over changes from the
    // registry in the background.
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshTenant());

    // Initialize deep link handling
    _deepLinkService.init((Uri uri) {
      _handleDeepLink(uri);
    });
  }

  Future<void> _initializeNotifications() async {
    try {
      final notificationService = ref.read(notificationServiceProvider);
      await notificationService.initialize();
      // Covers the race where auth finished before the initial message was
      // captured: the isInitialized branch in build() may have already fired
      // with nothing pending. handlePendingInitialMessage is idempotent.
      if (ref.read(authProvider).isInitialized) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          notificationService.handlePendingInitialMessage();
        });
      }
    } catch (e) {
      // Log error but don't crash the app
    }
  }

  Future<void> _refreshTenant() async {
    try {
      final tenant = ref.read(currentTenantProvider);
      final (:result, :movedTo) =
          await ref.read(currentTenantProvider.notifier).refreshFromRegistry();
      if (!mounted || tenant == null) return;

      switch (result) {
        case TenantRefreshResult.removed:
          await ref.read(tenantSwitchServiceProvider).leaveCurrentTenant();
          if (!mounted) return;
          AppRestartScope.restart(
            context,
            notice: '„${tenant.name}“ ist nicht mehr verfügbar. '
                'Bitte wähle deine Gemeinde.',
          );
        case TenantRefreshResult.moved:
          // The JWT belongs to the old host: log out and clear local data
          // first, then stay in the Gemeinde with its new configuration.
          await ref.read(tenantSwitchServiceProvider).switchTo(movedTo!);
          if (!mounted) return;
          AppRestartScope.restart(
            context,
            notice: '„${tenant.name}“ hat eine neue Adresse. '
                'Bitte melde dich erneut an.',
          );
        case TenantRefreshResult.noTenant ||
              TenantRefreshResult.updated ||
              TenantRefreshResult.failed:
          return;
      }
    } catch (e) {
      debugPrint('[Tenant] background refresh handling failed: $e');
    }
  }

  void _handleDeepLink(Uri uri) {
    final context = navigatorKey.currentContext;
    if (context == null) return;

    final tenant = ref.read(currentTenantProvider);
    final linkSlug = _deepLinkService.parseTenantSlug(uri);
    switch (decideLinkTenant(linkSlug: linkSlug, currentSlug: tenant?.slug)) {
      case LinkTenantDecision.open:
        _openLink(uri);
      case LinkTenantDecision.otherTenant:
        context.showAppSnackbar(otherTenantMessage(tenant!.name));
      case LinkTenantDecision.chooseTenant:
        _chooseTenantFromLink(uri, linkSlug!);
      case LinkTenantDecision.ignore:
        return;
    }
  }

  /// No Gemeinde chosen yet (the user is logged out then): offer the one from
  /// the link. Choosing is no switch, so nothing has to be cleared.
  Future<void> _chooseTenantFromLink(Uri uri, String slug) async {
    // A cold start delivers the same link twice; show only one dialog.
    if (_choosingTenantFromLink) return;
    _choosingTenantFromLink = true;
    try {
      TenantConfig? target;
      try {
        final tenants =
            await ref.read(tenantRegistryClientProvider).fetchTenants();
        target = tenants.where((t) => t.slug == slug).firstOrNull;
      } catch (e) {
        debugPrint('[DeepLink] registry not reachable: $e');
      }
      final context = navigatorKey.currentContext;
      if (!mounted || context == null || !context.mounted) return;
      if (target == null) {
        context.showAppSnackbar(kLinkTenantNotFoundMessage);
        return;
      }

      final confirmed = await showTextPopUpDialog(
        title: 'Gemeinde wählen?',
        description: chooseTenantFromLinkMessage(target.name),
        actions: (dialogCtx) => [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Abbrechen'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: const Text('Wählen'),
          ),
        ],
      );
      // The user may have picked a Gemeinde from the list meanwhile.
      if (confirmed != true || !mounted) return;
      if (ref.read(currentTenantProvider) != null) return;

      await ref.read(currentTenantProvider.notifier).select(target);
      await _appRouter.replaceAll([const MainRoute()]);
      _openLink(uri);
    } finally {
      _choosingTenantFromLink = false;
    }
  }

  /// Returns false — after sending the user Home with a hint — when the
  /// Gemeinde doesn't use [feature].
  bool _ensureFeature(TenantFeature feature) {
    if (ref.read(tenantFeaturesProvider).isEnabled(feature)) return true;
    _appRouter.navigate(const HomeNavigationRoute());
    navigatorKey.currentContext?.showAppSnackbar(kFeatureUnavailableMessage);
    return false;
  }

  void _openLink(Uri uri) {
    // Handle Jugendplatz scan deep links: claep://scan/<slug> or
    // https://<host>/scan/<slug>
    final scanSlug = _deepLinkService.parseScanSlug(uri);
    if (scanSlug != null) {
      // The guard would keep the page away, but the scan itself must not run.
      if (!_ensureFeature(TenantFeature.achievements)) return;
      _handleScanDeepLink(scanSlug);
      return;
    }

    // Handle shorts deep links: claep://shorts/123
    final shortsId = _deepLinkService.parseShortsId(uri);
    if (shortsId != null) {
      if (!_ensureFeature(TenantFeature.shorts)) return;
      _appRouter.navigate(
        shortsRouteFor(
          shortsId,
          newsEnabled: ref
              .read(tenantFeaturesProvider)
              .isEnabled(TenantFeature.news),
        ),
      );
      return;
    }

    // Handle event deep links: claep://events/abc123
    final eventId = _deepLinkService.parseEventId(uri);
    if (eventId != null) {
      if (!_ensureFeature(TenantFeature.events)) return;
      // Use NotificationDetailHandlerPage to fetch event data first
      _appRouter.push(
        NotificationDetailHandlerRoute(
          type: NotificationType.events,
          contentId: eventId,
        ),
      );
      return;
    }

    // Handle news deep links: claep://news/abc123
    final newsId = _deepLinkService.parseNewsId(uri);
    if (newsId != null) {
      if (!_ensureFeature(TenantFeature.news)) return;
      // Use NotificationDetailHandlerPage to fetch news data first
      _appRouter.push(
        NotificationDetailHandlerRoute(
          type: NotificationType.news,
          contentId: newsId,
        ),
      );
      return;
    }

    // Handle survey deep links: claep://surveys/abc123
    final surveyId = _deepLinkService.parseSurveyId(uri);
    if (surveyId != null) {
      if (!_ensureFeature(TenantFeature.surveys)) return;
      // Surveys don't have detail pages, navigate to overview
      _appRouter.navigate(const SurveysOverviewRoute());
      return;
    }
  }

  /// Bring the user into the Achievements section and — when logged in —
  /// record the scan (showing the unlock/result dialog). Logged-out users get
  /// the login prompt instead.
  void _handleScanDeepLink(String slug) {
    _appRouter.navigate(const AchievementsLandingRoute());
    final context = navigatorKey.currentContext;
    if (context == null) return;
    if (ref.read(demoGuestProvider)) {
      showDemoNotice(context);
      return;
    }
    if (!ref.read(authProvider).isAuthenticated) {
      LoginRequiredDialog.show(context, message: kAchievementsLoginMessage);
      return;
    }
    processScan(context, ref, slug);
  }

  @override
  void dispose() {
    _deepLinkService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeProvider);
    final themes = ref.watch(tenantThemeProvider);
    final authState = ref.watch(authProvider);

    // Remove splash screen once auth is initialized
    if (authState.isInitialized && !_splashRemoved) {
      _splashRemoved = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        FlutterNativeSplash.remove();
        // Navigator is mounted and auth is initialised here — safe to replay a
        // notification that cold-started the app so it lands on the detail page.
        ref.read(notificationServiceProvider).handlePendingInitialMessage();
      });
    }

    return MaterialApp.router(
      title: 'CLÄP',
      theme: themes.light,
      darkTheme: themes.dark,
      themeMode: themeMode,
      locale: const Locale('de', 'DE'),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('de', 'DE')],
      routerDelegate: _delegate,
      routeInformationParser: _parser,
    );
  }
}
