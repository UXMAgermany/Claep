import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/features/tenant/controllers/tenant_features_provider.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/shared/controllers/notification_provider.dart';
import 'package:claep/shared/extensions/padding_extension.dart';
import 'package:claep/shared/extensions/snackbar_extension.dart';
import 'package:claep/shared/widgets/connection_error_widget.dart';
import 'package:claep/shared/widgets/pattern_aware_scaffold.dart';
import 'package:claep/shared/widgets/sub_page_app_bar.dart';
import 'package:claep/shared/widgets/text.dart';

@RoutePage()
class ProfileSettingsNotificationsPage extends ConsumerWidget {
  const ProfileSettingsNotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(notificationSettingsProvider);
    final notifier = ref.read(notificationSettingsProvider.notifier);
    final features = ref.watch(tenantFeaturesProvider);
    final newsOn = features.isEnabled(TenantFeature.news);
    final eventsOn = features.isEnabled(TenantFeature.events);
    final surveysOn = features.isEnabled(TenantFeature.surveys);
    final groupsOn = features.isEnabled(TenantFeature.groups);

    // Group prefs sync to the backend first; on failure the toggle stays put
    // and the user gets a snackbar instead of a silently swallowed error.
    Future<void> setGroupPref(
      Future<void> Function(bool) setter,
      bool value,
    ) async {
      try {
        await setter(value);
      } catch (_) {
        if (context.mounted) {
          context.showAppSnackbar(
            'Einstellung konnte nicht gespeichert werden. '
            'Bitte versuche es später erneut.',
          );
        }
      }
    }

    return PatternAwareScaffold(
      appBar: SubPageAppBar(titleText: 'Benachrichtigungen'),
      body: SafeArea(
        child: settingsAsync.when(
          data: (settings) {
            final juzToggles = [
              if (newsOn)
                _NotificationToggleTile(
                  title: 'News',
                  semanticLabel: 'JUZ, News',
                  value: settings.newsEnabled,
                  onChanged: notifier.setNewsEnabled,
                ),
              if (eventsOn)
                _NotificationToggleTile(
                  title: 'Events',
                  semanticLabel: 'JUZ, Events',
                  value: settings.eventsEnabled,
                  onChanged: notifier.setEventsEnabled,
                ),
              if (surveysOn)
                _NotificationToggleTile(
                  title: 'Umfragen',
                  semanticLabel: 'JUZ, Umfragen',
                  value: settings.surveysEnabled,
                  onChanged: notifier.setSurveysEnabled,
                ),
            ];
            final groupToggles = [
              if (groupsOn && newsOn)
                _NotificationToggleTile(
                  title: 'News',
                  semanticLabel: 'Meine Gruppen, News',
                  value: settings.groupNewsEnabled,
                  onChanged: (v) =>
                      setGroupPref(notifier.setGroupNewsEnabled, v),
                ),
              if (groupsOn && eventsOn)
                _NotificationToggleTile(
                  title: 'Events',
                  semanticLabel: 'Meine Gruppen, Events',
                  value: settings.groupEventsEnabled,
                  onChanged: (v) =>
                      setGroupPref(notifier.setGroupEventsEnabled, v),
                ),
              if (groupsOn && surveysOn)
                _NotificationToggleTile(
                  title: 'Umfragen',
                  semanticLabel: 'Meine Gruppen, Umfragen',
                  value: settings.groupSurveysEnabled,
                  onChanged: (v) =>
                      setGroupPref(notifier.setGroupSurveysEnabled, v),
                ),
            ];

            return ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(
                    'Wähle aus, welche Push-Benachrichtigungen du bekommen willst, damit du immer up to date bist!',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),

                // JUZ: global broadcast notifications (topic-based).
                if (juzToggles.isNotEmpty) ...[
                  const _SectionHeader(title: 'JUZ'),
                  _SettingsCard(children: _withDividers(juzToggles)),
                ],

                // Meine Gruppen: content from the user's groups, delivered as
                // direct pushes and gated server-side by these per-type prefs.
                if (groupToggles.isNotEmpty) ...[
                  const _SectionHeader(title: 'Meine Gruppen'),
                  _SettingsCard(children: _withDividers(groupToggles)),
                ],
              ],
            ).withPaddingY(16);
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(
            child: ConnectionErrorWidget(
              errorMessage: 'Fehler beim Laden der Einstellungen',
              onRetry: () =>
                  ref.read(notificationSettingsProvider.notifier).refresh(),
            ),
          ),
        ),
      ),
    );
  }
}

/// Marked as a heading so VoiceOver can navigate by section and disambiguate
/// the otherwise identically-labelled toggles below.
class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
        child: HeadlineSmall(text: title),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;

  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

class _NotificationToggleTile extends StatelessWidget {
  final String title;

  /// Section-qualified a11y name (e.g. "Meine Gruppen, Umfragen") so VoiceOver
  /// disambiguates toggles sharing a visible label; visible [title] is excluded
  /// from semantics to avoid a duplicate announcement.
  final String semanticLabel;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _NotificationToggleTile({
    required this.title,
    required this.semanticLabel,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Row(
        children: [
          Expanded(
            child: ExcludeSemantics(
              child: BodyLarge(text: title).withPaddingLeft(16),
            ),
          ),
          Semantics(
            label: semanticLabel,
            child: Switch(
              value: value,
              onChanged: onChanged,
              thumbColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return Theme.of(context).colorScheme.onPrimary;
                }
                return null;
              }),
              trackColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return Theme.of(context).colorScheme.primary;
                }
                return Theme.of(context).colorScheme.surfaceContainerHighest;
              }),
            ),
          ),
        ],
      ),
    );
  }
}

/// Puts a divider between the visible toggles of a card.
List<Widget> _withDividers(List<Widget> tiles) => [
  for (var i = 0; i < tiles.length; i++) ...[
    if (i > 0) const Divider(height: 1),
    tiles[i],
  ],
];
