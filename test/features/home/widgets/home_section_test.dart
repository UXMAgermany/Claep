import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/home/widgets/home_section.dart';

void main() {
  Widget host(
    AsyncValue<List<String>> items, {
    List<String> Function(List<String>)? select,
    VoidCallback? onSeeAll,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: HomeSection<String>(
          title: 'News',
          items: items,
          select: select ?? ((all) => all),
          seeAllLabel: 'Alle News',
          onSeeAll: onSeeAll ?? () {},
          itemBuilder: (s) => Text(s, key: Key('item_$s')),
        ),
      ),
    );
  }

  testWidgets('loading shows the header and a spinner', (tester) async {
    await tester.pumpWidget(host(const AsyncValue.loading()));

    expect(find.text('News'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('error renders nothing', (tester) async {
    await tester.pumpWidget(host(AsyncValue.error('boom', StackTrace.empty)));

    expect(find.text('News'), findsNothing);
    expect(find.text('Alle News'), findsNothing);
  });

  testWidgets('an empty selection renders nothing', (tester) async {
    await tester.pumpWidget(
      host(AsyncValue.data(const ['a', 'b']), select: (_) => const <String>[]),
    );

    expect(find.text('News'), findsNothing);
  });

  testWidgets('data shows header, selected items and the see-all button', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        AsyncValue.data(const ['a', 'b', 'c']),
        select: (all) => all.take(2).toList(),
      ),
    );

    expect(find.text('News'), findsOneWidget);
    expect(find.byKey(const Key('item_a')), findsOneWidget);
    expect(find.byKey(const Key('item_b')), findsOneWidget);
    // select() trimmed the third entry.
    expect(find.byKey(const Key('item_c')), findsNothing);
    expect(find.text('Alle News'), findsOneWidget);
  });

  testWidgets('the header carries header semantics', (tester) async {
    await tester.pumpWidget(host(AsyncValue.data(const ['a'])));

    expect(
      find.descendant(
        of: find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.header == true,
        ),
        matching: find.text('News'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('tapping see-all invokes the callback', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      host(AsyncValue.data(const ['a']), onSeeAll: () => tapped = true),
    );

    await tester.tap(find.text('Alle News'));

    expect(tapped, isTrue);
  });
}
