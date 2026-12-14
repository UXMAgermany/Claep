import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/features/content/controllers/help_provider.dart';
import 'package:claep/features/tenant/controllers/tenant_provider.dart';
import 'package:claep/features/tenant/controllers/tenant_selection_entries.dart';
import 'package:claep/features/tenant/controllers/tenant_theme_provider.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/features/tenant/widgets/switch_tenant_dialog.dart';
import 'package:claep/features/tenant/widgets/tenant_selection_header.dart';
import 'package:claep/router/controllers/app_router.gr.dart';
import 'package:claep/shared/widgets/async_state_builder.dart';
import 'package:claep/shared/widgets/empty_state.dart';
import 'package:claep/shared/widgets/text.dart';

/// First screen without a chosen Gemeinde (Figma section „Onboarding“,
/// 63867:148617 and siblings): blue intro, then a sheet with search and the
/// list of Gemeinden.
///
/// With a chosen Gemeinde it is pushed to switch: back or the current
/// Gemeinde leave everything as it is, another one asks first
/// ([SwitchTenantDialog]).
@RoutePage()
class TenantSelectionPage extends ConsumerStatefulWidget {
  const TenantSelectionPage({super.key});

  @override
  ConsumerState<TenantSelectionPage> createState() =>
      _TenantSelectionPageState();
}

class _TenantSelectionPageState extends ConsumerState<TenantSelectionPage> {
  String _query = '';

  Future<void> _select(TenantConfig tenant) async {
    final current = ref.read(currentTenantProvider);
    if (current == null) {
      await ref.read(currentTenantProvider.notifier).select(tenant);
      if (!mounted) return;
      context.router.replaceAll([const MainRoute()]);
    } else if (current.slug == tenant.slug) {
      context.router.pop();
    } else {
      await SwitchTenantDialog.show(context, tenant);
    }
  }

  void _onQueryChanged(String value) {
    setState(() => _query = value);
    _announceResults(value);
  }

  /// The list changes silently while typing; VoiceOver users hear how many
  /// Gemeinden match (WCAG 4.1.3).
  void _announceResults(String query) {
    final tenants = ref.read(tenantListProvider).value;
    if (tenants == null || query.trim().isEmpty) return;
    final count = buildTenantSelectionEntries(tenants, query: query).length;
    final message = switch (count) {
      0 => 'Kein Ergebnis',
      1 => '1 Gemeinde',
      _ => '$count Gemeinden',
    };
    SemanticsService.sendAnnouncement(
      View.of(context),
      message,
      TextDirection.ltr,
    );
  }

  @override
  Widget build(BuildContext context) {
    // The intro always uses the light scheme: white on `primary` keeps its
    // contrast, while the dark scheme's `primary` is a pale blue.
    final lightTheme = ref.watch(tenantThemeProvider).light;
    final colors = Theme.of(context).colorScheme;
    final notice = ref.watch(tenantNoticeProvider);
    final isSwitching = ref.watch(currentTenantProvider) != null;

    // While typing a search, the keyboard leaves too little room for the
    // intro and the results; the intro steps aside.
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Scaffold(
      backgroundColor: lightTheme.colorScheme.primary,
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!keyboardOpen)
                // Capped, so large text sizes scroll the intro instead of
                // pushing the list off screen. Clip.none keeps the shapes
                // reaching into the status bar.
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: constraints.maxHeight * 0.45,
                  ),
                  child: SingleChildScrollView(
                    clipBehavior: Clip.none,
                    child: Theme(
                      data: lightTheme,
                      child: Stack(
                        children: [
                          const TenantSelectionHeader(),
                          if (isSwitching)
                            Positioned(
                              left: 4,
                              top: 8,
                              child: IconButton(
                                tooltip: 'Zurück',
                                icon: Icon(
                                  Icons.arrow_back,
                                  color: lightTheme.colorScheme.onPrimary,
                                ),
                                onPressed: () => context.router.pop(),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (notice != null) _Notice(notice),
                      Semantics(
                        header: true,
                        child: TitleLarge(text: 'Wähle deine Gemeinde'),
                      ),
                      const SizedBox(height: 16),
                      _SearchField(onChanged: _onQueryChanged),
                      const SizedBox(height: 16),
                      Expanded(child: _buildList()),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildList() {
    return AsyncStateBuilder<List<TenantConfig>>(
      value: ref.watch(tenantListProvider),
      onRetry: () => ref.invalidate(tenantListProvider),
      data: (tenants) {
        if (tenants.isEmpty) {
          return const EmptyState(
            title: 'Noch keine Gemeinde',
            message:
                'Gerade ist keine Gemeinde verfügbar. '
                'Schau später noch mal vorbei.',
          );
        }
        final entries = buildTenantSelectionEntries(tenants, query: _query);
        return ListView(
          padding: EdgeInsets.only(
            bottom: 16 + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            if (entries.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Center(child: BodyMedium(text: 'Kein Ergebnis')),
              ),
            for (final (index, entry) in entries.indexed)
              Padding(
                // 16 between groups, 8 below a letter, 12 between Gemeinden.
                padding: EdgeInsets.only(
                  top: index == 0
                      ? 0
                      : switch ((entries[index - 1], entry)) {
                          (TenantSelectionLetter(), _) => 8,
                          (TenantSelectionTenant(), TenantSelectionTenant()) =>
                            12,
                          _ => 16,
                        },
                ),
                child: _buildEntry(entry),
              ),
            const SizedBox(height: 16),
            Center(
              child: OutlinedButton(
                onPressed: () =>
                    context.router.push(const MissingTenantRoute()),
                child: const Text('Gemeinde nicht dabei?'),
              ),
            ),
            const SizedBox(height: 16),
            const _LegalLinks(),
          ],
        );
      },
    );
  }

  Widget _buildEntry(TenantSelectionEntry entry) {
    return switch (entry) {
      TenantSelectionDemo(:final tenant, :final label) => _TenantTile(
        label: label,
        semanticsLabel: '$label, Demo mit Beispieldaten',
        onTap: () => _select(tenant),
      ),
      TenantSelectionLetter(:final letter) => Semantics(
        header: true,
        child: Text(
          letter,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
      TenantSelectionTenant(:final tenant) => _TenantTile(
        label: tenant.name,
        onTap: () => _select(tenant),
      ),
    };
  }
}

class _Notice extends StatelessWidget {
  const _Notice(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: BodyMedium(text: text, color: colors.onErrorContainer),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    );
    return TextField(
      key: const Key('tenantSearchField'),
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: Theme.of(context).textTheme.bodyLarge,
      decoration: InputDecoration(
        hintText: 'Gemeinde suchen ...',
        filled: true,
        fillColor: colors.surfaceContainer,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 16,
        ),
        suffixIcon: Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Icon(Icons.search, color: colors.onSurfaceVariant),
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
      ),
    );
  }
}

class _TenantTile extends StatelessWidget {
  const _TenantTile({
    required this.label,
    required this.onTap,
    this.semanticsLabel,
  });

  final String label;
  final String? semanticsLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticsLabel ?? label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: TitleMedium(text: label),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Imprint and privacy policy; hidden when there is no Gemeinde to load them
/// from (see [legalTextsTenantProvider]).
class _LegalLinks extends ConsumerWidget {
  const _LegalLinks();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(legalTextsTenantProvider) == null) {
      return const SizedBox.shrink();
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 8,
      children: [
        TextButton(
          onPressed: () => context.router.push(const ImprintRoute()),
          child: const Text('Impressum'),
        ),
        TextButton(
          onPressed: () => context.router.push(PrivacyRoute()),
          child: const Text('Datenschutz'),
        ),
      ],
    );
  }
}
