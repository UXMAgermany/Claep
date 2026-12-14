import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/tenant/controllers/tenant_provider.dart';
import 'package:claep/features/tenant/controllers/tenant_switch_service.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/features/tenant/widgets/switch_tenant_dialog.dart';
import 'package:claep/shared/widgets/app_restart_scope.dart';

import '../../../helpers/test_tenant.dart';

const _target = TenantConfig(
  slug: 'eutin',
  name: 'Eutin',
  cmsUrl: 'http://eutin',
  apiToken: 'e',
  theme: TenantTheme.claep,
  features: {},
);

class _FakeSwitchService extends Fake implements TenantSwitchService {
  final switchedTo = <TenantConfig>[];

  @override
  Future<void> switchTo(TenantConfig tenant) async => switchedTo.add(tenant);
}

Widget _app(_FakeSwitchService service, {VoidCallback? onRestart}) =>
    AppRestartScope(
      onRestart: onRestart,
      builder: (context, notice) => ProviderScope(
        overrides: [
          tenantSwitchServiceProvider.overrideWithValue(service),
          currentTenantProvider.overrideWithBuild((ref, notifier) => testTenant),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => SwitchTenantDialog.show(context, _target),
              child: const Text('öffnen'),
            ),
          ),
        ),
      ),
    );

void main() {
  testWidgets('Wechseln wechselt zur gewählten Gemeinde und startet neu',
      (tester) async {
    final service = _FakeSwitchService();
    var restarts = 0;
    await tester.pumpWidget(_app(service, onRestart: () => restarts++));

    await tester.tap(find.text('öffnen'));
    await tester.pumpAndSettle();
    expect(find.text('Zu „Eutin“ wechseln?'), findsOneWidget);
    expect(find.textContaining('eigenes Konto'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Wechseln'));
    await tester.pumpAndSettle();

    expect(service.switchedTo, [_target]);
    expect(restarts, 1);
  });

  testWidgets('Abbrechen ändert nichts', (tester) async {
    final service = _FakeSwitchService();
    await tester.pumpWidget(_app(service));

    await tester.tap(find.text('öffnen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abbrechen'));
    await tester.pumpAndSettle();

    expect(service.switchedTo, isEmpty);
    expect(find.text('Zu „Eutin“ wechseln?'), findsNothing);
  });
}
