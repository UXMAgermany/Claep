import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/auth/widgets/welcome_header.dart';
import 'package:claep/features/auth/widgets/welcome_header_large.dart';
import 'package:claep/features/tenant/controllers/tenant_provider.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';

import '../../helpers/test_tenant.dart';

void main() {
  testWidgets('WelcomeHeader rendert ohne Overflow', (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentTenantProvider.overrideWithBuild((ref, notifier) => testTenant),
        ],
        child: const MaterialApp(
          home: Scaffold(body: Column(children: [WelcomeHeader()])),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  Future<void> pumpLarge(WidgetTester tester, TenantConfig tenant) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentTenantProvider.overrideWithBuild((ref, notifier) => tenant),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: WelcomeHeaderLarge()),
          ),
        ),
      ),
    );
  }

  testWidgets('WelcomeHeaderLarge rendert ohne Overflow', (tester) async {
    await pumpLarge(tester, testTenant);
    expect(find.text('Die Jugendapp für Testdorf'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('WelcomeHeaderLarge bricht lange Gemeindenamen um',
      (tester) async {
    const longName = TenantConfig(
      slug: 'lang',
      name: 'Sankt Peter-Ording am Nordseestrand und Umgebung',
      cmsUrl: 'http://cms.test',
      apiToken: 'token',
      theme: TenantTheme.claep,
      features: {},
    );
    await pumpLarge(tester, longName);
    expect(tester.takeException(), isNull);
  });
}
