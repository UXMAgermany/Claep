import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';

/// App bar action that marks the demo guest view. Renders nothing for
/// everyone else.
///
/// [isLastAction] adds the trailing gap to the screen edge when no other
/// action follows.
class DemoBadge extends ConsumerWidget {
  const DemoBadge({super.key, this.isLastAction = false});

  final bool isLastAction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(demoGuestProvider)) return const SizedBox.shrink();

    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(right: isLastAction ? 16 : 4),
      child: Center(
        child: Semantics(
          label: 'Demo-Modus',
          excludeSemantics: true,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: colorScheme.tertiaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Demo',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onTertiaryContainer,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
