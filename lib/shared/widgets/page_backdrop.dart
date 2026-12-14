import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/shared/controllers/background_provider.dart';
import 'package:claep/shared/widgets/pattern_background.dart';

/// The app background: the user's pattern, or `surfaceBright` when none is
/// set. Fills its parent.
///
/// [MainPage] paints it once behind all tabs. Pushed pages with a transparent
/// Scaffold paint it again under themselves, so the previous page doesn't
/// show through during the push transition.
class PageBackdrop extends ConsumerWidget {
  const PageBackdrop({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final pattern = ref.watch(backgroundProvider).resolve(theme.brightness);
    return pattern != null
        ? PatternBackground(pattern: pattern)
        : ColoredBox(color: theme.colorScheme.surfaceBright);
  }
}
