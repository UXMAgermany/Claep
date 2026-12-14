import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:claep/main.dart';
import 'package:claep/shared/models/app_exception.dart';
import 'package:claep/shared/models/notification_model.dart';
import 'package:claep/shared/services/api_client.dart';
import 'package:claep/shared/services/notification_service.dart';
import 'package:claep/shared/services/notification_settings_storage.dart';
import 'package:claep/features/surveys/controllers/surveys_provider.dart';
import 'package:claep/features/auth/controllers/auth_provider.dart';
import 'package:claep/features/tenant/controllers/tenant_features_provider.dart';
import 'package:claep/features/tenant/controllers/tenant_provider.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';

final notificationStorageProvider = Provider<NotificationSettingsStorage>((
  ref,
) {
  final prefs = ref.watch(sharedPreferenceProviderGlobal);
  return NotificationSettingsStorage(prefs.preferences);
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  final storage = ref.watch(notificationStorageProvider);
  final client = ref.watch(strapiClientProvider);
  final service = NotificationService(
    storage,
    navigatorKey,
    onSurveysRefreshNeeded: () {
      // Reading the list provider would start loading surveys.
      if (!ref.read(tenantFeaturesProvider).isEnabled(TenantFeature.surveys)) {
        return;
      }
      ref.read(surveysListProvider.notifier).refresh();
    },
    isAuthenticated: () {
      return ref.read(authProvider).isAuthenticated;
    },
    isNewsEnabled: () =>
        ref.read(tenantFeaturesProvider).isEnabled(TenantFeature.news),
    tenantSlug: () => ref.read(currentTenantProvider)?.slug,
    isFeatureEnabled: (f) => ref.read(tenantFeaturesProvider).isEnabled(f),
    onFcmTokenReceived: (token) async {
      try {
        final authState = ref.read(authProvider);
        if (!authState.isAuthenticated || authState.user == null) {
          debugPrint('[FCM] skip backend update — user not authenticated yet');
          return;
        }
        final userId = authState.user!.id;
        final fingerprint = '$userId:$token';
        final lastSynced = await storage.getLastSyncedFcmFingerprint();
        if (lastSynced == fingerprint) {
          debugPrint(
            '[FCM] backend already has this token for user $userId — skip',
          );
          return;
        }
        // Seed the backend with current "Meine Gruppen" prefs alongside the
        // token so a fresh login starts with the correct delivery state.
        final settings = await storage.getSettings();
        final response = await client.put(
          '/api/users/$userId',
          body: {
            'fcmToken': token,
            'groupNewsEnabled': settings.groupNewsEnabled,
            'groupEventsEnabled': settings.groupEventsEnabled,
            'groupSurveysEnabled': settings.groupSurveysEnabled,
          },
          useUserAuth: true,
        );
        if (response.statusCode >= 200 && response.statusCode < 300) {
          await storage.setLastSyncedFcmFingerprint(fingerprint);
          debugPrint('[FCM] token synced to backend for user $userId');
        } else {
          debugPrint(
            '[FCM] backend rejected token sync: HTTP ${response.statusCode} — ${response.body}',
          );
        }
      } catch (e) {
        debugPrint('[FCM] failed to send token to backend: $e');
      }
    },
    onFcmTokenClear: () async {
      try {
        final authState = ref.read(authProvider);
        if (!authState.isAuthenticated || authState.user == null) {
          debugPrint('[FCM] skip backend clear — user not authenticated');
          return;
        }
        final userId = authState.user!.id;
        final response = await client.put(
          '/api/users/$userId',
          body: {'fcmToken': null},
          useUserAuth: true,
        );
        if (response.statusCode >= 200 && response.statusCode < 300) {
          debugPrint('[FCM] backend token cleared for user $userId');
        } else {
          debugPrint(
            '[FCM] backend rejected token clear: HTTP ${response.statusCode} — ${response.body}',
          );
        }
      } catch (e) {
        debugPrint('[FCM] failed to clear token in backend: $e');
      }
    },
  );
  ref.onDispose(() => service.dispose());
  return service;
});

/// Pushes "Meine Gruppen" prefs to the backend, which gates group-scoped pushes
/// (sent directly to device tokens, bypassing local topic subscriptions).
Future<bool> syncGroupNotificationPrefs(
  StrapiClient client,
  String userId,
  NotificationSettings settings,
) async {
  final response = await client.put(
    '/api/users/$userId',
    body: {
      'groupNewsEnabled': settings.groupNewsEnabled,
      'groupEventsEnabled': settings.groupEventsEnabled,
      'groupSurveysEnabled': settings.groupSurveysEnabled,
    },
    useUserAuth: true,
  );
  return response.statusCode >= 200 && response.statusCode < 300;
}

class NotificationSettingsNotifier
    extends StateNotifier<AsyncValue<NotificationSettings>> {
  final NotificationSettingsStorage _storage;
  final NotificationService _service;

  /// Invoked after a "Meine Gruppen" pref changes so it can be synced to the
  /// backend, where delivery is actually gated.
  final Future<void> Function(NotificationSettings settings)?
  _onGroupPrefsChanged;

  NotificationSettingsNotifier(
    this._storage,
    this._service, {
    Future<void> Function(NotificationSettings settings)? onGroupPrefsChanged,
    // A private field can't be a named initializing formal, so assign here.
    // ignore: prefer_initializing_formals
  }) : _onGroupPrefsChanged = onGroupPrefsChanged,
       super(const AsyncValue.loading()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    state = const AsyncValue.loading();
    try {
      final settings = await _storage.getSettings();
      state = AsyncValue.data(settings);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> setNewsEnabled(bool enabled) async {
    await _updateSetting((settings) async {
      await _storage.setNewsEnabled(enabled);
      if (enabled) {
        await _service.subscribeToTopic(NotificationType.news);
      } else {
        await _service.unsubscribeFromTopic(NotificationType.news);
      }
      return settings.copyWith(newsEnabled: enabled);
    });
  }

  Future<void> setEventsEnabled(bool enabled) async {
    await _updateSetting((settings) async {
      await _storage.setEventsEnabled(enabled);
      if (enabled) {
        await _service.subscribeToTopic(NotificationType.events);
      } else {
        await _service.unsubscribeFromTopic(NotificationType.events);
      }
      return settings.copyWith(eventsEnabled: enabled);
    });
  }

  Future<void> setSurveysEnabled(bool enabled) async {
    await _updateSetting((settings) async {
      await _storage.setSurveysEnabled(enabled);
      if (enabled) {
        await _service.subscribeToTopic(NotificationType.surveys);
      } else {
        await _service.unsubscribeFromTopic(NotificationType.surveys);
      }
      return settings.copyWith(surveysEnabled: enabled);
    });
  }

  // "Meine Gruppen" toggles are sync-first: delivery is gated server-side, so
  // sync to the backend before persisting locally and only on success — a sync
  // error keeps the old state and surfaces to the UI. No topic subscribe here;
  // group pushes go directly to device tokens.
  Future<void> setGroupNewsEnabled(bool enabled) => _updateGroupPref(
    (settings) => settings.copyWith(groupNewsEnabled: enabled),
    () => _storage.setGroupNewsEnabled(enabled),
  );

  Future<void> setGroupEventsEnabled(bool enabled) => _updateGroupPref(
    (settings) => settings.copyWith(groupEventsEnabled: enabled),
    () => _storage.setGroupEventsEnabled(enabled),
  );

  Future<void> setGroupSurveysEnabled(bool enabled) => _updateGroupPref(
    (settings) => settings.copyWith(groupSurveysEnabled: enabled),
    () => _storage.setGroupSurveysEnabled(enabled),
  );

  Future<void> _updateGroupPref(
    NotificationSettings Function(NotificationSettings settings) apply,
    Future<void> Function() persist,
  ) async {
    final currentState = state;
    if (!currentState.hasValue) return;

    final updated = apply(currentState.value!);
    // Throws on a failed sync — the toggle then stays unchanged.
    await _onGroupPrefsChanged?.call(updated);
    await persist();
    state = AsyncValue.data(updated);
  }

  Future<void> _updateSetting(
    Future<NotificationSettings> Function(NotificationSettings settings) update,
  ) async {
    final currentState = state;
    if (!currentState.hasValue) return;

    final currentSettings = currentState.value!;
    try {
      final newSettings = await update(currentSettings);
      state = AsyncValue.data(newSettings);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      // Reload to restore previous state
      await _loadSettings();
    }
  }

  Future<void> refresh() async {
    await _loadSettings();
  }
}

final notificationSettingsProvider =
    StateNotifierProvider<
      NotificationSettingsNotifier,
      AsyncValue<NotificationSettings>
    >((ref) {
      final storage = ref.watch(notificationStorageProvider);
      final service = ref.watch(notificationServiceProvider);
      final client = ref.watch(strapiClientProvider);
      return NotificationSettingsNotifier(
        storage,
        service,
        onGroupPrefsChanged: (settings) async {
          final authState = ref.read(authProvider);
          if (!authState.isAuthenticated || authState.user == null) {
            debugPrint(
              '[GroupPrefs] skip backend sync — user not authenticated',
            );
            return;
          }
          final userId = authState.user!.id;
          final ok = await syncGroupNotificationPrefs(
            client,
            userId.toString(),
            settings,
          );
          if (!ok) {
            debugPrint('[GroupPrefs] backend rejected group prefs sync');
            throw AppException('Einstellung konnte nicht gespeichert werden.');
          }
          debugPrint('[GroupPrefs] synced to backend for user $userId');
        },
      );
    });

final fcmTokenProvider = FutureProvider<String?>((ref) async {
  final service = ref.watch(notificationServiceProvider);
  return await service.getToken();
});

final notificationStreamProvider = StreamProvider<AppNotification>((ref) {
  final service = ref.watch(notificationServiceProvider);
  return service.onNotificationReceived;
});
