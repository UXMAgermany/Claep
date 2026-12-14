import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/features/groups/controllers/groups_provider.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';
import 'package:claep/features/tenant/controllers/tenant_features_provider.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/shared/controllers/group_filter_provider.dart';
import 'package:claep/shared/widgets/demo_locked.dart';
import 'package:claep/shared/widgets/text.dart';

/// Single-select group filter for the feature overviews. „Alle" (default) applies
/// no filter (backend returns global + own-group posts); each other item filters
/// to one group from `myGroupsProvider`.
class GroupDropdown extends ConsumerStatefulWidget {
  /// Feature key (`'news'`/`'events'`/`'surveys'`) for the persisted filter, so
  /// each overview page keeps its own.
  final String featureKey;

  const GroupDropdown({super.key, required this.featureKey});

  @override
  ConsumerState<GroupDropdown> createState() => _GroupDropdownState();
}

class _GroupDropdownState extends ConsumerState<GroupDropdown> {
  final MenuController _menuController = MenuController();
  bool _isOpen = false;

  @override
  Widget build(BuildContext context) {
    // Without the groups area there is nothing to filter by — and nothing
    // should load the group list.
    if (!ref.watch(tenantFeaturesProvider).isEnabled(TenantFeature.groups)) {
      return const SizedBox.shrink();
    }

    // The demo guest has no groups to filter by; the chip only shows the
    // demo notice and never loads „Meine Gruppen".
    if (ref.watch(demoGuestProvider)) {
      return DemoLocked(
        child: FilterChip(
          label: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              LabelLarge(text: 'Gruppe'),
              SizedBox(width: 4),
              Icon(Icons.arrow_drop_down, size: 18),
            ],
          ),
          selected: false,
          onSelected: (_) {},
        ),
      );
    }

    final theme = Theme.of(context);
    final filter = ref.watch(groupFilterProvider(widget.featureKey));

    final groups = ref.watch(groupFilterOptionsProvider);

    String labelFor(String? value) {
      if (value == null) return 'Alle';
      for (final g in groups) {
        if (g.documentId == value) return g.name;
      }
      // Filter points at a group missing from the current list (e.g. after a
      // demotion, or leaving a hidden group); fallback avoids empty chip text.
      return 'Gruppe';
    }

    final hasSelection = filter != null;
    final selectedLabel = labelFor(filter);
    final chipForeground = hasSelection
        ? theme.colorScheme.onSecondaryContainer
        : null;

    return MenuAnchor(
      controller: _menuController,
      onOpen: () => setState(() => _isOpen = true),
      onClose: () => setState(() => _isOpen = false),
      style: const MenuStyle(minimumSize: WidgetStatePropertyAll(Size(112, 0))),
      builder: (context, controller, child) {
        // `expanded` makes the open/closed state audible to screen readers —
        // visually only the arrow icon carries it (WCAG 4.1.2).
        return Semantics(
          expanded: _isOpen,
          child: FilterChip(
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: LabelLarge(
                    text: hasSelection ? selectedLabel : 'Gruppe',
                    color: chipForeground,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  _isOpen ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                  size: 18,
                  color: chipForeground,
                ),
              ],
            ),
            selected: hasSelection,
            showCheckmark: hasSelection,
            checkmarkColor: chipForeground,
            onSelected: (_) {
              if (_menuController.isOpen) {
                _menuController.close();
              } else {
                _menuController.open();
              }
            },
          ),
        );
      },
      menuChildren: [
        for (final group in groups)
          _menuItem(
            theme: theme,
            label: group.name,
            isSelected: filter == group.documentId,
            onPressed: () => _select(group.documentId),
          ),
      ],
    );
  }

  void _select(String? value) {
    _menuController.close();
    // Tapping the active option deselects it (like CategoryDropdown), so the
    // unfiltered default is reachable again.
    final notifier = ref.read(groupFilterProvider(widget.featureKey).notifier);
    final current = ref.read(groupFilterProvider(widget.featureKey));
    notifier.set(current == value ? null : value);
  }

  Widget _menuItem({
    required ThemeData theme,
    required String label,
    required bool isSelected,
    required VoidCallback onPressed,
  }) {
    return MenuItemButton(
      leadingIcon: isSelected
          ? Icon(
              Icons.check,
              size: 18,
              color: theme.colorScheme.onSecondaryContainer,
            )
          : null,
      style: isSelected
          ? MenuItemButton.styleFrom(
              backgroundColor: theme.colorScheme.secondaryContainer,
              foregroundColor: theme.colorScheme.onSecondaryContainer,
            )
          : null,
      onPressed: onPressed,
      child: LabelLarge(
        text: label,
        color: isSelected ? theme.colorScheme.onSecondaryContainer : null,
      ),
    );
  }
}
