import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/home/widgets/home_section_button.dart';

void main() {
  testWidgets('rendert das Label', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HomeSectionButton(label: 'Alle News', onPressed: () {}),
        ),
      ),
    );

    expect(find.text('Alle News'), findsOneWidget);
  });

  testWidgets('löst onPressed beim Tap aus', (tester) async {
    var tapped = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HomeSectionButton(
            label: 'Alle Events',
            onPressed: () => tapped++,
          ),
        ),
      ),
    );

    await tester.tap(find.byType(HomeSectionButton));
    await tester.pump();

    expect(tapped, 1);
  });
}
