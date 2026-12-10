import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/shared/widgets/app_restart_scope.dart';

final _counterProvider = StateProvider<int>((ref) => 0);
final _noticeProvider = Provider<String?>((ref) => null);

class _Probe extends ConsumerWidget {
  const _Probe();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        Text('count ${ref.watch(_counterProvider)}'),
        Text('notice ${ref.watch(_noticeProvider)}'),
        TextButton(
          onPressed: () => ref.read(_counterProvider.notifier).state++,
          child: const Text('inc'),
        ),
        TextButton(
          onPressed: () => AppRestartScope.restart(context, notice: 'weg'),
          child: const Text('restart'),
        ),
      ],
    );
  }
}

void main() {
  testWidgets('Neustart verwirft den Provider-Zustand und reicht den Hinweis durch',
      (tester) async {
    var restarts = 0;
    await tester.pumpWidget(
      AppRestartScope(
        onRestart: () => restarts++,
        builder: (context, notice) => ProviderScope(
          overrides: [_noticeProvider.overrideWithValue(notice)],
          child: const MaterialApp(home: Scaffold(body: _Probe())),
        ),
      ),
    );

    await tester.tap(find.text('inc'));
    await tester.pump();
    expect(find.text('count 1'), findsOneWidget);
    expect(find.text('notice null'), findsOneWidget);

    await tester.tap(find.text('restart'));
    await tester.pump();

    expect(find.text('count 0'), findsOneWidget);
    expect(find.text('notice weg'), findsOneWidget);
    expect(restarts, 1);
  });
}
