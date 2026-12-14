import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:claep/router/controllers/app_router.gr.dart';
import 'package:claep/shared/theme/theme.dart';
import 'package:claep/shared/widgets/pattern_aware_scaffold.dart';
import 'package:claep/shared/widgets/sub_page_app_bar.dart';
import 'package:claep/shared/widgets/text.dart';

/// „Gemeinde nicht dabei?“ from the selection screen (Figma 63874:154077):
/// suggest the Gemeinde or get in touch.
@RoutePage()
class MissingTenantPage extends StatelessWidget {
  const MissingTenantPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PatternAwareScaffold(
      appBar: const SubPageAppBar(titleText: 'Gemeinde nicht dabei?'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        children: const [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: BodyMedium(
              text: 'CLÄP ist noch nicht überall verfügbar. Du kannst deine '
                  'Gemeinde vorschlagen oder mit uns ins Gespräch kommen, um '
                  'Fragen zu klären und die Möglichkeiten für deine Gemeinde '
                  'einzuschätzen.',
            ),
          ),
          SizedBox(height: 16),
          _OptionCard(
            title: 'Du vermisst deine Gemeinde in CLÄP?',
            text: 'Sag uns, welche Gemeinde dir fehlt. Dein Vorschlag hilft '
                'uns zu sehen, wo Interesse besteht.',
            buttonLabel: 'Gemeinde vorschlagen',
            onPressed: _openSuggestion,
          ),
          SizedBox(height: 16),
          _OptionCard(
            title: 'Du möchtest CLÄP für deine Gemeinde kennenlernen?',
            text: 'Wenn du in Verwaltung, Jugendpflege oder Politik arbeitest, '
                'kannst du Kontakt aufnehmen und mehr über CLÄP erfahren.',
            buttonLabel: 'Kontakt aufnehmen',
            onPressed: _openContact,
          ),
        ],
      ),
    );
  }
}

void _openSuggestion(BuildContext context) =>
    context.router.push(const TenantSuggestionRoute());

void _openContact(BuildContext context) =>
    context.router.push(const ContactRequestRoute());

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.title,
    required this.text,
    required this.buttonLabel,
    required this.onPressed,
  });

  final String title;
  final String text;
  final String buttonLabel;
  final void Function(BuildContext context)? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            container: true,
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium
                  ?.merge(emphasizedTextTheme.titleMedium)
                  .copyWith(color: colors.onSurface),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            text,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          Center(
            child: OutlinedButton(
              onPressed: onPressed == null ? null : () => onPressed!(context),
              child: Text(buttonLabel),
            ),
          ),
        ],
      ),
    );
  }
}
