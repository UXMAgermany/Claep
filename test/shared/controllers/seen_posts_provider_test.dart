import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/auth/controllers/auth_provider.dart';
import 'package:claep/features/auth/models/auth_state.dart';
import 'package:claep/shared/controllers/seen_posts_provider.dart';
import 'package:claep/shared/utils/badge_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_auth_notifier.dart';

/// _load() runs async in the constructor; spin until it flags loaded.
Future<void> _awaitLoaded(SeenPostsNotifier notifier) async {
  for (var i = 0; i < 200 && !notifier.isLoaded; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

int _daysAgoMs(int days) =>
    DateTime.now().subtract(Duration(days: days)).millisecondsSinceEpoch;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SeenPostsNotifier age-based prune', () {
    test('drops ids seen beyond the retention window, keeps recent ones',
        () async {
      SharedPreferences.setMockInitialValues({
        'seenPostIds': ['recent', 'old'],
        'seenPostAt': jsonEncode({
          'recent': _daysAgoMs(3),
          'old': _daysAgoMs(kNewBadgeWindowDays + 5),
        }),
      });
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(seenPostsProvider.notifier);
      await _awaitLoaded(notifier);

      expect(container.read(seenPostsProvider), {'recent'});
      expect(container.read(persistedPostsProvider), {'recent'});
    });

    test('migration: legacy ids without timestamps are kept, not lost',
        () async {
      SharedPreferences.setMockInitialValues({
        'seenPostIds': ['a', 'b'],
      });
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(seenPostsProvider.notifier);
      await _awaitLoaded(notifier);

      // No reappearing badges: every legacy id survives the first load.
      expect(container.read(seenPostsProvider), {'a', 'b'});

      // Timestamps are now persisted so the next start can prune by age.
      final prefs = await SharedPreferences.getInstance();
      final stored =
          jsonDecode(prefs.getString('seenPostAt')!) as Map<String, dynamic>;
      expect(stored.keys.toSet(), {'a', 'b'});
    });

    test('markAsSeen records a timestamp for the id', () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(seenPostsProvider.notifier);
      await _awaitLoaded(notifier);

      notifier.markAsSeen('x');
      // markAsSeen fires _save() without awaiting; let it flush.
      await Future<void>.delayed(Duration.zero);

      final prefs = await SharedPreferences.getInstance();
      final stored =
          jsonDecode(prefs.getString('seenPostAt')!) as Map<String, dynamic>;
      expect(stored.containsKey('x'), isTrue);
      expect(prefs.getStringList('seenPostIds'), contains('x'));
    });
  });

  group('SeenPostsNotifier firstLoginAt', () {
    ProviderContainer containerFor({required bool loggedIn}) {
      final container = ProviderContainer(
        overrides: [
          authProvider.overrideWith((ref) {
            final notifier =
                FakeAuthNotifier(ref.read(sessionManagerProvider), ref);
            if (loggedIn) notifier.state = const AuthState(jwt: 'jwt');
            return notifier;
          }),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('ausgeloggt null, auch wenn ein früherer Login gespeichert ist',
        () async {
      // A demo guest after a logout must not see „Neu" badges.
      SharedPreferences.setMockInitialValues({'firstLoginAt': _daysAgoMs(10)});
      final container = containerFor(loggedIn: false);
      final notifier = container.read(seenPostsProvider.notifier);
      await _awaitLoaded(notifier);

      expect(notifier.firstLoginAt, isNull);
    });

    test('eingeloggt der gespeicherte Zeitpunkt', () async {
      final stored = _daysAgoMs(10);
      SharedPreferences.setMockInitialValues({'firstLoginAt': stored});
      final container = containerFor(loggedIn: true);
      final notifier = container.read(seenPostsProvider.notifier);
      await _awaitLoaded(notifier);

      expect(
        notifier.firstLoginAt,
        DateTime.fromMillisecondsSinceEpoch(stored),
      );
    });
  });
}
