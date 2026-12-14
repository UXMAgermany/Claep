import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/shared/models/notification_model.dart';
import 'package:claep/shared/services/notification_service.dart';
import 'package:claep/shared/services/notification_settings_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late NotificationSettingsStorage storage;

  setUp(() async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final prefs = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(),
    );
    storage = NotificationSettingsStorage(prefs);
  });

  tearDown(dotenv.clean);

  group('NotificationService mit USE_FIREBASE=false', () {
    setUp(() => dotenv.loadFromString(envString: 'USE_FIREBASE=false'));

    test('laesst sich ohne initialisiertes Firebase konstruieren', () {
      expect(
        () => NotificationService(storage, GlobalKey<NavigatorState>()),
        returnsNormally,
      );
    });

    test('initialize schreibt keinen Permission-Status in den Storage',
        () async {
      final service = NotificationService(
        storage,
        GlobalKey<NavigatorState>(),
      );

      await service.initialize();

      final settings = await storage.getSettings();
      expect(settings.permissionGranted, isFalse);
    });

    test('syncFcmTokenToBackend meldet keinen Token an das Backend', () async {
      var tokenSyncs = 0;
      final service = NotificationService(
        storage,
        GlobalKey<NavigatorState>(),
        onFcmTokenReceived: (_) async => tokenSyncs++,
      );

      await service.syncFcmTokenToBackend();

      expect(tokenSyncs, 0);
    });

    test('Topic-Aufrufe sind ohne Firebase No-ops, auch mit Tenant', () async {
      final service = NotificationService(
        storage,
        GlobalKey<NavigatorState>(),
        tenantSlug: () => 'wolkenheim',
        isFeatureEnabled: (_) => true,
      );

      await expectLater(service.subscribeToEnabledTopics(), completes);
      await expectLater(service.unsubscribeFromAllTopics(), completes);
      await expectLater(
        service.subscribeToTopic(NotificationType.news),
        completes,
      );
    });
  });
}
