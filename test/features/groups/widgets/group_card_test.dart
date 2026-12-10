import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/groups/models/group_model.dart';
import 'package:claep/features/groups/widgets/group_card.dart';

void main() {
  testWidgets('Demo: Screenreader sagt Beitreten als nicht verfügbar an',
      (tester) async {
    final semantics = tester.ensureSemantics();
    final group = Group(
      id: 1,
      documentId: 'doc-1',
      name: 'Sport-Gruppe',
      description: '',
      reviewStatus: GroupReviewStatus.approved,
      createdAt: DateTime(2024),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: GroupCard(
              group: group,
              action: GroupCardAction.demo,
              onTap: () {},
            ),
          ),
        ),
      ),
    );

    expect(
      find.semantics.byLabel(RegExp('beitreten in der Demo nicht verfügbar')),
      findsOne,
    );
    expect(find.text('Gruppe beitreten'), findsOneWidget);
    semantics.dispose();
  });
}
