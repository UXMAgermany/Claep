import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/shared/widgets/group_scope_meta.dart';

import '../../helpers/test_tenant.dart';

Future<void> _pump(WidgetTester tester, Set<TenantFeature> features) {
  return tester.pumpWidget(
    ProviderScope(
      overrides: [featuresOverride(features)],
      child: const MaterialApp(
        home: Scaffold(body: GroupScopeMeta(groupName: 'Sport')),
      ),
    ),
  );
}

void main() {
  testWidgets('zeigt die Gruppe, wenn Gruppen an sind', (tester) async {
    await _pump(tester, {TenantFeature.groups});
    expect(find.text('Sport'), findsOneWidget);
    expect(find.bySemanticsLabel('Aus der Gruppe Sport'), findsOneWidget);
  });

  testWidgets('zeigt nichts, wenn Gruppen aus sind', (tester) async {
    await _pump(tester, {TenantFeature.news});
    expect(find.text('Sport'), findsNothing);
    expect(find.bySemanticsLabel('Aus der Gruppe Sport'), findsNothing);
  });
}
