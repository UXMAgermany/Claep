import 'package:flutter/widgets.dart';

typedef AppRestartBuilder = Widget Function(
  BuildContext context,
  String? notice,
);

/// Rebuilds everything below it from scratch — a new subtree key discards all
/// widget state and, with a [ProviderScope] inside [builder], all provider
/// state. [notice] is handed to the fresh app (e.g. to explain why it
/// restarted).
class AppRestartScope extends StatefulWidget {
  const AppRestartScope({super.key, required this.builder, this.onRestart});

  final AppRestartBuilder builder;

  /// Runs right before the rebuild, e.g. to replace global keys that must not
  /// be carried over into the new tree.
  final VoidCallback? onRestart;

  static void restart(BuildContext context, {String? notice}) {
    context.findAncestorStateOfType<_AppRestartScopeState>()!._restart(notice);
  }

  @override
  State<AppRestartScope> createState() => _AppRestartScopeState();
}

class _AppRestartScopeState extends State<AppRestartScope> {
  Key _key = UniqueKey();
  String? _notice;

  void _restart(String? notice) {
    widget.onRestart?.call();
    setState(() {
      _key = UniqueKey();
      _notice = notice;
    });
  }

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(key: _key, child: widget.builder(context, _notice));
  }
}
