import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/auth/controllers/auth_provider.dart';
import 'package:claep/features/groups/controllers/groups_provider.dart';
import 'package:claep/features/groups/models/group_model.dart';
import 'package:claep/features/groups/screens/group_detail_page.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';
import 'package:claep/shared/widgets/demo_locked.dart';

import '../../../helpers/fake_auth_notifier.dart';

void main() {
  testWidgets('Demo-Gast: Einstellungen mit Demo-Zusatz und Demo-Hinweis',
      (tester) async {
    final group = Group(
      id: 1,
      documentId: 'doc-1',
      name: 'Sport-Gruppe',
      description: '',
      reviewStatus: GroupReviewStatus.approved,
      createdAt: DateTime(2024),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(
            (ref) => FakeAuthNotifier(ref.read(sessionManagerProvider), ref),
          ),
          demoGuestProvider.overrideWithValue(true),
          groupDetailProvider('doc-1').overrideWith((ref) async => group),
        ],
        child: const MaterialApp(home: GroupDetailPage(documentId: 'doc-1')),
      ),
    );
    await tester.pumpAndSettle();

    final settings = find.byTooltip('Einstellungen, $kDemoLockedHint');
    expect(settings, findsOneWidget);

    await tester.tap(settings);
    await tester.pumpAndSettle();
    expect(find.text(kDemoNotice), findsOneWidget);
  });
}
