import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:claep/features/profile/screens/profile_settings_notifications_page.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/shared/controllers/notification_provider.dart';
import 'package:claep/shared/models/notification_model.dart';

import '../../../helpers/test_tenant.dart';

class _FakeSettingsNotifier
    extends StateNotifier<AsyncValue<NotificationSettings>>
    with Mock
    implements NotificationSettingsNotifier {
  _FakeSettingsNotifier()
    : super(const AsyncValue.data(NotificationSettings.defaultSettings()));
}

Future<void> _pump(WidgetTester tester, Set<TenantFeature> features) {
  return tester.pumpWidget(
    ProviderScope(
      overrides: [
        featuresOverride(features),
        demoGuestProvider.overrideWithValue(false),
        notificationSettingsProvider.overrideWith(
          (ref) => _FakeSettingsNotifier(),
        ),
      ],
      child: const MaterialApp(home: ProfileSettingsNotificationsPage()),
    ),
  );
}

void main() {
  testWidgets('alle Bereiche an: alle Schalter sichtbar', (tester) async {
    await _pump(tester, {
      TenantFeature.news,
      TenantFeature.events,
      TenantFeature.surveys,
      TenantFeature.groups,
    });

    expect(find.bySemanticsLabel(RegExp('^JUZ, ')), findsNWidgets(3));
    expect(find.bySemanticsLabel(RegExp('^Meine Gruppen, ')), findsNWidgets(3));
  });

  testWidgets('nur News und Events, ohne Gruppen', (tester) async {
    await _pump(tester, {TenantFeature.news, TenantFeature.events});

    expect(find.bySemanticsLabel('JUZ, News'), findsOneWidget);
    expect(find.bySemanticsLabel('JUZ, Events'), findsOneWidget);
    expect(find.bySemanticsLabel('JUZ, Umfragen'), findsNothing);
    expect(find.text('Meine Gruppen'), findsNothing);
  });

  testWidgets('kein Push-Bereich an: keine Abschnitte', (tester) async {
    await _pump(tester, {TenantFeature.groups, TenantFeature.achievements});

    expect(find.text('JUZ'), findsNothing);
    expect(find.text('Meine Gruppen'), findsNothing);
  });
}
