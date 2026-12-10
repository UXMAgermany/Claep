import 'package:flutter/material.dart';
import 'package:claep/shared/widgets/text.dart';

/// Flat container for [SettingsTile]s (surfaceContainerLowest, no radius).
class SettingsCard extends StatelessWidget {
  final List<Widget> tiles;
  const SettingsCard({super.key, required this.tiles});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(color: colors.surfaceContainerLowest),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: tiles,
      ),
    );
  }
}

/// Reusable settings tile: icon, label, optional description/trailing, disabled
/// state, and an internal divider controlled via [isLast].
class SettingsTile extends StatelessWidget {
  final IconData? icon;
  final String label;

  /// Secondary description; shown only when not [disabled].
  final String? description;

  final VoidCallback? onTap;

  final Color? iconColor;

  final Color? textColor;

  /// When `true`, **no** divider is rendered below the tile.
  final bool isLast;

  /// Disabled: ignores taps, greys out, and shows [disabledHint] instead of
  /// [description].
  final bool disabled;

  /// Hint under the label when [disabled], explaining why the action is blocked.
  final String? disabledHint;

  final Widget? trailing;

  const SettingsTile({
    super.key,
    this.icon,
    required this.label,
    this.description,
    this.onTap,
    this.iconColor,
    this.textColor,
    this.isLast = false,
    this.disabled = false,
    this.disabledHint,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final fadedColor = colors.onSurface.withValues(alpha: 0.38);
    final effectiveIconColor =
        disabled ? fadedColor : (iconColor ?? colors.onSurfaceVariant);
    final effectiveTextColor =
        disabled ? fadedColor : (textColor ?? colors.onSurface);

    final Widget? subtitleWidget = !disabled && description != null
        ? BodyMedium(
            text: description!,
            color: colors.onSurfaceVariant,
            softWrap: true,
          )
        : disabled && disabledHint != null
            ? BodySmall(text: disabledHint!, color: fadedColor)
            : null;

    final Widget tile = InkWell(
      onTap: disabled ? null : onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 24, color: effectiveIconColor),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (subtitleWidget == null)
                          const SizedBox(height: 8),
                        BodyLarge(text: label, color: effectiveTextColor),
                        if (subtitleWidget != null)
                          subtitleWidget
                        else
                          const SizedBox(height: 8),
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 8),
                    trailing!,
                  ],
                ],
              ),
            ),
            if (!isLast)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Divider(height: 1),
              ),
          ],
        ),
      ),
    );

    // A11y: a tappable row without a trailing control announces as a button;
    // rows with a trailing widget (e.g. a Switch) keep that control's semantics.
    if (disabled || onTap == null || trailing != null) return tile;
    return Semantics(
      button: true,
      label: description != null ? '$label, $description' : label,
      excludeSemantics: true,
      child: tile,
    );
  }
}
