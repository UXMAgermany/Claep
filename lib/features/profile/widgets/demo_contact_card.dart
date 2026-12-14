import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:claep/router/controllers/app_router.gr.dart';
import 'package:claep/shared/widgets/text.dart';

/// Below the settings list for the demo guest: invites people from
/// administration, youth work or politics to get in touch.
class DemoContactCard extends StatelessWidget {
  const DemoContactCard({super.key});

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
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            header: true,
            child: const TitleMediumEmphasized(
              text: 'Du möchtest CLÄP für deine Gemeinde kennenlernen?',
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 8),
          BodyMedium(
            text: 'Wenn du in Verwaltung, Jugendpflege oder Politik arbeitest, '
                'kannst du Kontakt aufnehmen und mehr über CLÄP erfahren.',
            color: colorScheme.onSurfaceVariant,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () =>
                context.router.root.push(const ContactRequestRoute()),
            child: const Text('Kontakt aufnehmen'),
          ),
        ],
      ),
    );
  }
}
