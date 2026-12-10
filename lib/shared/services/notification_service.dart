// ignore_for_file: prefer_initializing_formals

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:firebase_messaging/firebase_messaging.dart'
    as firebase_messaging;
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/router/controllers/app_router.gr.dart';
import 'package:claep/router/controllers/shorts_route.dart';
import 'package:claep/shared/constants/notification_constants.dart';
import 'package:claep/shared/models/notification_model.dart';
import 'package:claep/shared/services/notification_settings_storage.dart';
import 'package:claep/shared/services/notification_topics.dart';
import 'package:claep/shared/utils/env_config.dart';

// Top-level function for background message handling
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(
  firebase_messaging.RemoteMessage message,
) async {
  // Handle background messages here if needed
}

class NotificationService {
  late final firebase_messaging.FirebaseMessaging _firebaseMessaging =
      firebase_messaging.FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final NotificationSettingsStorage _storage;
  final GlobalKey<NavigatorState> _navigatorKey;
  final VoidCallback? _onSurveysRefreshNeeded;
  final bool Function()? _isAuthenticated;
  final bool Function()? _isNewsEnabled;
  final Future<void> Function(String token)? _onFcmTokenReceived;
  final Future<void> Function()? _onFcmTokenClear;
  final String? Function()? _tenantSlug;
  final bool Function(TenantFeature feature)? _isFeatureEnabled;

  firebase_messaging.RemoteMessage? _pendingInitialMessage;
  bool _initialMessageHandled = false;

  final StreamController<AppNotification> _notificationController =
      StreamController<AppNotification>.broadcast();

  Stream<AppNotification> get onNotificationReceived =>
      _notificationController.stream;

  final List<StreamSubscription<dynamic>> _subscriptions = [];

  /// Push notifications are powered by Firebase. With [EnvConfig.useFirebase]
  /// off, every entry point that talks to Firebase turns into a no-op, so
  /// callers do not have to know about the flag.
  bool get _pushEnabled => EnvConfig.useFirebase;

  NotificationService(
    this._storage,
    this._navigatorKey, {
    VoidCallback? onSurveysRefreshNeeded,
    bool Function()? isAuthenticated,
    bool Function()? isNewsEnabled,
    Future<void> Function(String token)? onFcmTokenReceived,
    Future<void> Function()? onFcmTokenClear,
    String? Function()? tenantSlug,
    bool Function(TenantFeature feature)? isFeatureEnabled,
  })  : _onSurveysRefreshNeeded = onSurveysRefreshNeeded,
        _isAuthenticated = isAuthenticated,
        _isNewsEnabled = isNewsEnabled,
        _onFcmTokenReceived = onFcmTokenReceived,
        _onFcmTokenClear = onFcmTokenClear,
        _tenantSlug = tenantSlug,
        _isFeatureEnabled = isFeatureEnabled;

  /// Initialize the notification service.
  ///
  /// Runs at app start, BEFORE any login. Reads the current permission status
  /// without prompting, wires up message/token listeners, and only fetches the
  /// FCM token if permission was already granted on a previous run.
  ///
  /// Permission requests, topic subscriptions, and the backend token sync are
  /// deferred to the auth controller (see [requestPermissionsAndSetup] and
  /// [subscribeToEnabledTopics]) so that logged-out users do not receive
  /// broadcast notifications.
  Future<void> initialize() async {
    if (!_pushEnabled) return;
    try {
      // Capture the cold-start launch message immediately; handling is deferred
      // to [handlePendingInitialMessage] once the router + auth are ready.
      _pendingInitialMessage = await _firebaseMessaging.getInitialMessage();

      final settings = await _firebaseMessaging.getNotificationSettings();
      final isAuthorized = settings.authorizationStatus ==
          firebase_messaging.AuthorizationStatus.authorized;
      await _storage.setPermissionGranted(isAuthorized);

      // Local notifications can be initialised without requesting permission;
      // the actual permission prompt is owned by FirebaseMessaging.
      await _initializeLocalNotifications();

      // Register listeners up front so they are ready as soon as the user
      // logs in and permission is granted — no app restart required.
      _subscriptions.addAll([
        _firebaseMessaging.onTokenRefresh.listen((newToken) {
          debugPrint('[FCM] onTokenRefresh fired: ${_tokenPrefix(newToken)}');
          _storage.saveFcmToken(newToken);
          _onFcmTokenReceived?.call(newToken);
        }),
        firebase_messaging.FirebaseMessaging.onMessage.listen(
          _handleForegroundMessage,
        ),
        firebase_messaging.FirebaseMessaging.onMessageOpenedApp.listen(
          _handleMessageTap,
        ),
      ]);
      firebase_messaging.FirebaseMessaging.onBackgroundMessage(
        firebaseMessagingBackgroundHandler,
      );

      if (isAuthorized) {
        if (Platform.isIOS) {
          try {
            await _firebaseMessaging.getAPNSToken();
          } catch (e) {
            debugPrint('[FCM] getAPNSToken failed: $e');
          }
        }

        String? token;
        try {
          token = await _firebaseMessaging.getToken();
        } catch (e) {
          debugPrint('[FCM] getToken failed during initialize: $e');
        }
        if (token != null) {
          debugPrint('[FCM] initial token acquired: ${_tokenPrefix(token)}');
          await _storage.saveFcmToken(token);
          await _onFcmTokenReceived?.call(token);
        } else {
          debugPrint(
            '[FCM] no token on initialize — relying on onTokenRefresh',
          );
        }
      }
    } catch (e) {
      debugPrint('Error initializing notification service: $e');
      // Don't rethrow - let the app continue without notifications
    }
  }

  void handlePendingInitialMessage() {
    if (_initialMessageHandled) return;
    final message = _pendingInitialMessage;
    if (message == null) return;
    // Navigator not mounted yet — stay pending so a later caller can retry.
    if (_navigatorKey.currentContext == null) return;
    _initialMessageHandled = true;
    _pendingInitialMessage = null;
    _handleMessageTap(message);
  }

  /// Request notification permissions
  Future<firebase_messaging.NotificationSettings> _requestPermissions() async {
    return await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
  }

  /// Request system notification permission and finish the FCM setup.
  ///
  /// Called by the auth controller after a successful login / auto-login so
  /// the permission prompt only appears in an authenticated context. On
  /// already-granted devices this is a quick no-op aside from the token fetch.
  Future<void> requestPermissionsAndSetup() async {
    if (!_pushEnabled) return;
    try {
      final settings = await _requestPermissions();
      final isAuthorized = settings.authorizationStatus ==
          firebase_messaging.AuthorizationStatus.authorized;
      await _storage.setPermissionGranted(isAuthorized);
      if (!isAuthorized) return;

      if (Platform.isIOS) {
        try {
          await _firebaseMessaging.getAPNSToken();
        } catch (e) {
          debugPrint(
            '[FCM] requestPermissionsAndSetup: getAPNSToken failed: $e',
          );
        }
      }

      String? token = await _storage.getFcmToken();
      if (token == null) {
        try {
          token = await _firebaseMessaging.getToken();
        } catch (e) {
          debugPrint('[FCM] requestPermissionsAndSetup: getToken failed: $e');
        }
        if (token != null) {
          await _storage.saveFcmToken(token);
          await _onFcmTokenReceived?.call(token);
        }
      }
    } catch (e) {
      debugPrint('[FCM] requestPermissionsAndSetup: unexpected error: $e');
    }
  }

  /// Clear the FCM token in the backend and locally.
  ///
  /// MUST run before the auth/session token is cleared — the backend PUT is
  /// authenticated and silently fails once the JWT is gone.
  Future<void> clearFcmTokenInBackend() async {
    try {
      await _onFcmTokenClear?.call();
    } catch (e) {
      debugPrint('[FCM] clearFcmTokenInBackend: backend clear failed: $e');
    }
    if (_pushEnabled) {
      try {
        await _firebaseMessaging.deleteToken();
      } catch (e) {
        debugPrint('[FCM] clearFcmTokenInBackend: deleteToken failed: $e');
      }
    }
    await _storage.clearFcmToken();
  }

  /// Subscribe to the Gemeinde's topics based on user settings and the
  /// areas the Gemeinde uses.
  Future<void> subscribeToEnabledTopics() async {
    if (!_pushEnabled) return;
    final settings = await _storage.getSettings();
    final slug = _tenantSlug?.call();
    final topics = topicsToSubscribe(
      slug: slug,
      settings: settings,
      isEnabled: (f) => _isFeatureEnabled?.call(f) ?? false,
    );
    // A failed unsubscribe (e.g. offline) must not block the subscriptions.
    for (final topic in staleTopics(slug: slug, wanted: topics)) {
      try {
        await _firebaseMessaging.unsubscribeFromTopic(topic);
      } catch (e) {
        debugPrint('[FCM] unsubscribe from $topic failed: $e');
      }
    }
    for (final topic in topics) {
      await _firebaseMessaging.subscribeToTopic(topic);
    }
  }

  /// Unsubscribe from all notification topics (used on logout). Runs while
  /// the Gemeinde is still stored, so its slug is the one being left.
  Future<void> unsubscribeFromAllTopics() async {
    if (!_pushEnabled) return;
    for (final topic in topicsToUnsubscribe(_tenantSlug?.call())) {
      await _firebaseMessaging.unsubscribeFromTopic(topic);
    }
  }

  /// Initialize local notifications for foreground display
  Future<void> _initializeLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings(
      NotificationConstants.androidIconResource,
    );
    // requestXxxPermission flags are kept off here — permission is owned by
    // FirebaseMessaging.requestPermission(), which only runs after login.
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    // Create Android notification channel
    const androidChannel = AndroidNotificationChannel(
      NotificationConstants.notificationChannelId,
      NotificationConstants.notificationChannelName,
      description: NotificationConstants.notificationChannelDescription,
      importance: Importance.high,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);
  }

  /// Handle foreground messages (show local notification)
  Future<void> _handleForegroundMessage(
    firebase_messaging.RemoteMessage message,
  ) async {
    final notification = AppNotification.fromPayload({
      'id': message.messageId ?? '',
      'type': message.data['type'] ?? 'news',
      'title': message.notification?.title ?? '',
      'body': message.notification?.body ?? '',
      'data': message.data,
    });

    // Emit to stream
    _notificationController.add(notification);

    // Show local notification
    await _showLocalNotification(notification);
  }

  /// Show local notification
  Future<void> _showLocalNotification(AppNotification notification) async {
    const androidDetails = AndroidNotificationDetails(
      NotificationConstants.notificationChannelId,
      NotificationConstants.notificationChannelName,
      channelDescription: NotificationConstants.notificationChannelDescription,
      importance: Importance.high,
      priority: Priority.high,
      icon: NotificationConstants.androidIconResource,
    );

    const iosDetails = DarwinNotificationDetails();

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Encode notification data as JSON for tap handling
    final payloadData = {
      'type': notification.type.toJson(),
      'contentId': notification.data['id'],
    };

    await _localNotifications.show(
      id: notification.id.hashCode,
      title: notification.title,
      body: notification.body,
      notificationDetails: details,
      payload: jsonEncode(payloadData),
    );
  }

  /// Handle notification tap (from background or terminated state)
  void _handleMessageTap(firebase_messaging.RemoteMessage message) {
    final notification = AppNotification.fromPayload({
      'id': message.messageId ?? '',
      'type': message.data['type'] ?? 'news',
      'title': message.notification?.title ?? '',
      'body': message.notification?.body ?? '',
      'data': message.data,
    });

    _notificationController.add(notification);
    _navigateToContent(notification);
  }

  /// Handle local notification tap (in-app notification)
  void _onNotificationTap(NotificationResponse response) {
    final payload = response.payload;
    if (payload == null) return;

    try {
      // Parse the JSON payload
      final data = jsonDecode(payload) as Map<String, dynamic>;
      final typeString = data['type'] as String?;
      final contentId = data['contentId'] as String?;

      if (typeString == null) return;

      // Parse notification type
      final type = NotificationType.values.firstWhere(
        (e) => e.toJson() == typeString,
        orElse: () => NotificationType.news,
      );

      // Use shared navigation logic
      _navigateToContentInternal(type, contentId);
    } catch (e) {
      debugPrint('Error handling notification tap: $e');
    }
  }

  /// Shared navigation logic for both background and in-app notification taps
  void _navigateToContentInternal(NotificationType type, String? contentId) {
    final context = _navigatorKey.currentContext;
    if (context == null) return;

    // Dismiss any open bottom sheets, dialogs, or other modal popups
    // so the user lands cleanly on the target route.
    Navigator.of(
      context,
      rootNavigator: true,
    ).popUntil((route) => route is! PopupRoute);

    // Auth check: if user is not logged in, navigate to overview
    // (auth guards on overview routes will redirect to logged-out page)
    if (_isAuthenticated != null && !_isAuthenticated()) {
      switch (type) {
        case NotificationType.news:
        case NotificationType.shorts:
          context.router.navigate(const NewsOverviewRoute());
          break;
        case NotificationType.events:
          context.router.navigate(const EventsOverviewRoute());
          break;
        case NotificationType.surveys:
          context.router.navigate(const SurveysOverviewRoute());
          break;
      }
      return;
    }

    // Surveys always go to overview (no detail page)
    if (type == NotificationType.surveys) {
      _onSurveysRefreshNeeded?.call();
      context.router.navigate(const SurveysOverviewRoute());
      return;
    }

    // Shorts navigate to shorts feed (no detail page)
    if (type == NotificationType.shorts) {
      context.router.navigate(
        shortsRouteFor(
          contentId,
          newsEnabled: _isNewsEnabled?.call() ?? true,
        ),
      );
      return;
    }

    // If contentId exists, navigate to detail page via the registered
    // top-level auto_route. Mixing Material Navigator API with auto_route's
    // tab stack caused canPop=true on the active tab (MainPage hid its AppBar)
    // and racy pop/navigate sequences in the handler.
    if (contentId != null) {
      context.router.push(
        NotificationDetailHandlerRoute(type: type, contentId: contentId),
      );
      return;
    }

    // No contentId: Navigate to overview
    switch (type) {
      case NotificationType.news:
        context.router.navigate(const NewsOverviewRoute());
        break;
      case NotificationType.events:
        context.router.navigate(const EventsOverviewRoute());
        break;
      case NotificationType.surveys:
        context.router.navigate(const SurveysOverviewRoute());
        break;
      case NotificationType.shorts:
        context.router.navigate(const NewsOverviewRoute());
        break;
    }
  }

  /// Subscribe to a notification topic
  Future<void> subscribeToTopic(NotificationType type) async {
    if (!_pushEnabled) return;
    final slug = _tenantSlug?.call();
    if (slug == null) return;
    await _firebaseMessaging.subscribeToTopic(tenantTopic(slug, type));
  }

  /// Unsubscribe from a notification topic
  Future<void> unsubscribeFromTopic(NotificationType type) async {
    if (!_pushEnabled) return;
    final slug = _tenantSlug?.call();
    if (slug == null) return;
    await _firebaseMessaging.unsubscribeFromTopic(tenantTopic(slug, type));
  }

  /// Get current FCM token
  Future<String?> getToken() async {
    if (!_pushEnabled) return null;
    return await _firebaseMessaging.getToken();
  }

  /// Trigger an FCM token sync to the backend.
  ///
  /// Called after a successful login or auto-login so the freshly-authenticated
  /// user gets their token persisted server-side. The initial token fetch in
  /// [initialize] runs before authentication, so its callback intentionally
  /// no-ops; this method is the catch-up.
  ///
  /// Tries the locally cached token first, falls back to a fresh
  /// [FirebaseMessaging.getToken] call (which on iOS may also need APNS).
  Future<void> syncFcmTokenToBackend() async {
    if (!_pushEnabled) return;
    try {
      String? token = await _storage.getFcmToken();

      if (token == null) {
        if (Platform.isIOS) {
          try {
            await _firebaseMessaging.getAPNSToken();
          } catch (e) {
            debugPrint('[FCM] sync: getAPNSToken failed: $e');
          }
        }
        try {
          token = await _firebaseMessaging.getToken();
        } catch (e) {
          debugPrint('[FCM] sync: getToken failed: $e');
        }
        if (token != null) {
          await _storage.saveFcmToken(token);
        }
      }

      if (token == null) {
        debugPrint('[FCM] sync: no token available — nothing to send');
        return;
      }

      debugPrint('[FCM] sync: pushing token ${_tokenPrefix(token)} to backend');
      await _onFcmTokenReceived?.call(token);
    } catch (e) {
      debugPrint('[FCM] sync: unexpected error: $e');
    }
  }

  String _tokenPrefix(String token) =>
      token.length > 8 ? '${token.substring(0, 8)}…' : token;

  /// Delete FCM token
  Future<void> deleteToken() async {
    if (!_pushEnabled) return;
    await _firebaseMessaging.deleteToken();
    await _storage.clearFcmToken();
  }

  /// Navigate to content based on notification type
  void _navigateToContent(AppNotification notification) {
    final contentId = notification.data['id'] as String?;
    _navigateToContentInternal(notification.type, contentId);
  }

  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    _subscriptions.clear();
    _notificationController.close();
  }
}
