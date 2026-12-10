import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:claep/router/controllers/app_router.gr.dart';
import 'package:claep/shared/widgets/text.dart';

/// Top of Home for the demo guest: explains the demo and offers the way to a
/// real Gemeinde.
class DemoWelcomeCard extends StatelessWidget {
  const DemoWelcomeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Semantics(
            header: true,
            child: const HeadlineSmallEmphasized(
              text: 'Willkommen im Demo-Modus',
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 12),
          BodyMedium(
            text: 'Entdecke, wie Informationen, Events und Beteiligung '
                'Jugendliche erreichen.',
            color: colorScheme.onSurfaceVariant,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () =>
                context.router.root.push(const TenantSelectionRoute()),
            child: const Text('Andere Gemeinde auswählen'),
          ),
        ],
      ),
    );
  }
}
