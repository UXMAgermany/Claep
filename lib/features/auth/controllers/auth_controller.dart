import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:claep/shared/utils/date_format_helper.dart';
import 'package:claep/features/auth/models/auth_state.dart';
import 'package:claep/features/auth/models/user_model.dart';
import 'package:claep/shared/controllers/seen_posts_provider.dart';
import 'package:claep/shared/controllers/session_manager.dart';
import 'package:claep/features/events/controllers/events_provider.dart';
import 'package:claep/shared/services/api_client.dart';
import 'package:claep/shared/services/matomo_service.dart';
import 'package:claep/shared/controllers/notification_provider.dart';
import 'package:claep/shared/models/app_exception.dart';
import 'package:claep/shared/services/error_handler.dart';
import 'package:claep/features/tenant/controllers/tenant_provider.dart';

String? _extractErrorMessage(Map<String, dynamic> responseBody) {
  final error = responseBody["error"];
  if (error is Map) {
    return error["message"];
  } else if (error is String) {
    return error;
  }
  return responseBody["message"];
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._sessionManager, this._ref) : super(const AuthState()) {
    initializeAuth();
  }

  final SessionManager _sessionManager;
  final Ref _ref;

  StrapiClient get _client => _ref.read(strapiClientProvider);

  Future<void> initializeAuth() async {
    await getCurrentUser();
  }

  Future<void> register(
    String email,
    String password,
    String nickname,
    String firstname,
    String lastname,
    DateTime birthday,
    String? avatarPath,
    bool trackingEnabled,
    bool canCreateGroup,
  ) async {
    state = state.copyWith(isLoading: true);

    try {
      final response = await _client.post(
        '/api/auth/local/register',
        body: {
          "email": email,
          "password": password,
          "username": nickname,
          "firstname": firstname,
          "lastname": lastname,
          "birthday": DateFormatHelper.formatToStrapiDate(birthday),
          "avatarPath": avatarPath,
          "trackingEnabled": trackingEnabled,
          "canCreateGroup": canCreateGroup,
        },
      );

      if (response.statusCode != 200) {
        String? errorMessage;
        try {
          final responseBody = jsonDecode(response.body);
          if (responseBody is Map<String, dynamic>) {
            errorMessage = _extractErrorMessage(responseBody);
          }
        } catch (_) {}
        throw AppException(
          ErrorHandler.parseError(
            errorMessage ?? 'Fehlercode ${response.statusCode}',
            statusCode: response.statusCode,
          ),
        );
      }
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true);

    try {
      final response = await _client.post(
        '/api/auth/local',
        body: {"identifier": email, "password": password},
      );

      final responseBody = jsonDecode(response.body);
      if (response.statusCode == 200) {
        try {
          await _sessionManager.saveToken(responseBody["jwt"]);

          final user = User.fromJson(responseBody["user"], _client.baseUrl);
          state = state.copyWith(
            jwt: responseBody["jwt"],
            user: user,
            isLoading: false,
            isInitialized: true,
          );

          await _ref.read(seenPostsProvider.notifier).markFirstLoginIfNeeded();

          MatomoService().updateTrackingConsent(user);

          try {
            final notificationService = _ref.read(notificationServiceProvider);
            await notificationService.requestPermissionsAndSetup();
            await notificationService.syncFcmTokenToBackend();
            await notificationService.subscribeToEnabledTopics();
          } catch (_) {}
        } catch (e) {
          state = state.copyWith(isLoading: false);
          throw AppException(
            "User konnte nicht gespeichert werden: ${e.toString()}",
          );
        }
      } else {
        state = state.copyWith(isLoading: false);
        throw AppException(
          ErrorHandler.parseError(
            _extractErrorMessage(responseBody) ?? 'Request failed',
            statusCode: response.statusCode,
          ),
        );
      }
    } catch (e) {
      state = state.copyWith(isLoading: false);
      if (e is AppException) rethrow;
      throw AppException(ErrorHandler.parseError(e));
    }
  }

  Future<void> getCurrentUser() async {
    var token = await _sessionManager.getToken();
    // An account belongs to exactly one Gemeinde. Without a chosen one there
    // is no CMS to validate the token against (e.g. first start after the
    // multi-tenant update), so drop it locally and continue as logged out.
    if (_ref.read(currentTenantProvider) == null && token != null) {
      await _sessionManager.clearToken();
      token = null;
    }
    if (token == null) {
      // Drop leftover Firebase topic subscriptions from before topics were
      // gated on login, so a logged-out user gets no broadcast notifications.
      try {
        final notificationService = _ref.read(notificationServiceProvider);
        await notificationService.unsubscribeFromAllTopics();
      } catch (_) {}
      state = state.copyWith(isInitialized: true);
      return;
    }

    try {
      final response = await _client.get(
        '/api/users/me',
        queryParams: {'populate': 'savedEvents'},
        useUserAuth: true,
      );

      if (response.statusCode == 200) {
        final responseBody = jsonDecode(response.body);
        final user = User.fromJson(responseBody, _client.baseUrl);
        state = state.copyWith(jwt: token, user: user, isInitialized: true);
        // Existing-user migration: a valid JWT at startup would otherwise
        // never set firstLoginAt, leaving the badge cutoff empty.
        await _ref.read(seenPostsProvider.notifier).markFirstLoginIfNeeded();
        MatomoService().updateTrackingConsent(user);
        try {
          final notificationService = _ref.read(notificationServiceProvider);
          await notificationService.requestPermissionsAndSetup();
          await notificationService.syncFcmTokenToBackend();
          await notificationService.subscribeToEnabledTopics();
        } catch (_) {}
      } else if (response.statusCode == 401) {
        try {
          final notificationService = _ref.read(notificationServiceProvider);
          await notificationService.unsubscribeFromAllTopics();
        } catch (_) {}
        await _sessionManager.clearToken();
        state = state.copyWith(isInitialized: true);
      } else {
        // 5xx says nothing about token validity (e.g. deploy at startup);
        // only 401 logs out, otherwise keep the session.
        state = state.copyWith(jwt: token, isInitialized: true);
      }
    } catch (e) {
      // Network error at startup: keep the token valid rather than logging
      // out. OfflineBanner shows the state; Profile offers a retry.
      state = state.copyWith(jwt: token, isInitialized: true);
    }
  }

  /// Deletes the logged-in user's own account; the CMS checks [password]
  /// (issue #35). Throws an [AppException] with the CMS's German message,
  /// e.g. for a wrong password, and leaves the session untouched then.
  Future<void> deleteProfile(String password) async {
    if (state.user == null) return;
    state = state.copyWith(isLoading: true);

    try {
      final response = await _client.post(
        '/api/users/me/delete',
        body: {'password': password},
        useUserAuth: true,
      );

      if (response.statusCode != 200) {
        final responseBody = jsonDecode(response.body);
        throw AppException(
          ErrorHandler.parseError(
            _extractErrorMessage(responseBody) ?? 'Request failed',
            statusCode: response.statusCode,
          ),
        );
      }
    } finally {
      state = state.copyWith(isLoading: false);
    }

    // Clear local auth only after the backend delete succeeded.
    await logout();
  }

  Future<User?> updateAvatar(String avatarPath) async {
    if (state.user == null) throw AppException('Du bist nicht eingeloggt.');
    state = state.copyWith(isLoading: true);

    try {
      final response = await _client.put(
        '/api/users/${state.user!.id}',
        body: {"avatarPath": avatarPath},
        useUserAuth: true,
      );

      if (response.statusCode == 200) {
        final user = User.fromJson(jsonDecode(response.body), _client.baseUrl);
        state = state.copyWith(user: user);
        return user;
      } else {
        final responseBody = jsonDecode(response.body);
        throw AppException(
          ErrorHandler.parseError(
            _extractErrorMessage(responseBody) ?? 'Request failed',
            statusCode: response.statusCode,
          ),
        );
      }
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<User?> updateNickname(String nickname) async {
    if (state.user == null) throw AppException('Du bist nicht eingeloggt.');
    state = state.copyWith(isLoading: true);

    try {
      final response = await _client.put(
        '/api/users/${state.user!.id}',
        body: {"username": nickname},
        useUserAuth: true,
      );

      if (response.statusCode == 200) {
        final user = User.fromJson(jsonDecode(response.body), _client.baseUrl);
        state = state.copyWith(user: user);
        return user;
      } else {
        final responseBody = jsonDecode(response.body);
        throw AppException(
          ErrorHandler.parseError(
            _extractErrorMessage(responseBody) ?? 'Request failed',
            statusCode: response.statusCode,
          ),
        );
      }
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    if (state.user == null) throw AppException('Du bist nicht eingeloggt.');
    state = state.copyWith(isLoading: true);

    try {
      final response = await _client.post(
        '/api/auth/change-password',
        body: {
          "currentPassword": currentPassword,
          "password": newPassword,
          "passwordConfirmation": newPassword,
        },
        useUserAuth: true,
      );

      if (response.statusCode != 200) {
        final responseBody = jsonDecode(response.body);
        throw AppException(
          ErrorHandler.parseError(
            _extractErrorMessage(responseBody) ?? 'Request failed',
            statusCode: response.statusCode,
          ),
        );
      }
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> forgotPassword(String email) async {
    state = state.copyWith(isLoading: true);

    try {
      final response = await _client.post(
        '/api/auth/forgot-password',
        body: {"email": email},
      );

      if (response.statusCode != 200) {
        final responseBody = jsonDecode(response.body);
        throw AppException(
          ErrorHandler.parseError(
            _extractErrorMessage(responseBody) ?? 'Request failed',
            statusCode: response.statusCode,
          ),
        );
      }
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> loadSession() async {
    final token = await _sessionManager.getToken();
    if (token == null) return;

    final response = await _client.get(
      '/api/users/me',
      queryParams: {'populate': 'savedEvents'},
      useUserAuth: true,
    );

    if (response.statusCode == 200) {
      final user = User.fromJson(jsonDecode(response.body), _client.baseUrl);
      state = state.copyWith(jwt: token, user: user);
      MatomoService().updateTrackingConsent(user);
    }
  }

  Future<void> logout() async {
    try {
      final notificationService = _ref.read(notificationServiceProvider);
      await notificationService.unsubscribeFromAllTopics();
      // Backend clear must run while the auth header is still valid.
      await notificationService.clearFcmTokenInBackend();
    } catch (_) {}

    await _sessionManager.clearToken();
    MatomoService().updateTrackingConsent(null);
    // isInitialized stays true so a re-login without restart doesn't hang the
    // profile tab forever in the loading spinner.
    state = const AuthState(isInitialized: true);
  }

  Future<void> toggleEventBookmark(int eventId) async {
    if (state.user == null) throw AppException('Du bist nicht eingeloggt.');

    final user = state.user!;
    final eventsController = _ref.read(eventsControllerProvider);

    try {
      final List<int> updatedSavedEvents;
      if (user.hasEventSaved(eventId)) {
        await eventsController.removeSavedEvent(user.id, eventId);
        updatedSavedEvents = List<int>.from(user.savedEvents)..remove(eventId);
      } else {
        await eventsController.addSavedEvent(user.id, eventId);
        updatedSavedEvents = List<int>.from(user.savedEvents)..add(eventId);
      }

      state = state.copyWith(
        user: User(
          id: user.id,
          registerDate: user.registerDate,
          nickname: user.nickname,
          email: user.email,
          firstname: user.firstname,
          lastname: user.lastname,
          localAvatarId: user.localAvatarId,
          avatarPath: user.avatarPath,
          birthday: user.birthday,
          savedEvents: updatedSavedEvents,
          isCLAEPAdmin: user.isCLAEPAdmin,
        ),
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException(ErrorHandler.parseError(e));
    }
  }
}
