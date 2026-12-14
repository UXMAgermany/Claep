import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/achievements/controllers/achievement_check.dart';
import 'package:claep/features/achievements/controllers/achievements_controller.dart';
import 'package:claep/features/achievements/controllers/achievements_provider.dart';
import 'package:claep/features/achievements/models/achievement_unlock.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';

import '../../../helpers/mock_strapi_client.mocks.dart';
import '../../../helpers/test_tenant.dart';

class _CountingController extends AchievementsController {
  _CountingController() : super(MockStrapiClient());

  int calls = 0;

  @override
  Future<List<AchievementUnlock>> check({List<String>? keys}) async {
    calls++;
    return const [];
  }
}

Future<void> _runCheck(
  WidgetTester tester,
  _CountingController controller,
  Set<TenantFeature> features,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        featuresOverride(features),
        achievementsControllerProvider.overrideWithValue(controller),
      ],
      child: MaterialApp(
        home: Consumer(
          builder: (context, ref, _) => TextButton(
            onPressed: () =>
                runAchievementCheck(context, ref, keys: ['allgemein.test']),
            child: const Text('check'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('check'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Achievements an: Check läuft', (tester) async {
    final controller = _CountingController();
    await _runCheck(tester, controller, {TenantFeature.achievements});
    expect(controller.calls, 1);
  });

  testWidgets('Achievements aus: kein Request', (tester) async {
    final controller = _CountingController();
    await _runCheck(tester, controller, {TenantFeature.news});
    expect(controller.calls, 0);
  });
}
