import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Whole-number spinner (Figma node `61710:43095`): minus / number / plus
/// segments. The middle segment is a `TextField` masked as plain text so users
/// can type larger values directly; invalid inputs clamp to `min` on commit.
class NumberSpinner extends StatefulWidget {
  final int value;

  final ValueChanged<int> onChanged;

  /// Lower bound (default 1). The minus button is disabled at `value == min`
  /// and invalid inputs clamp to it.
  final int min;

  final String decrementTooltip;

  final String incrementTooltip;

  /// Optional Semantics-label builder (VoiceOver); default `'Anzahl: $value'`.
  final String Function(int value)? semanticsLabelBuilder;

  const NumberSpinner({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.decrementTooltip = 'Eins weniger',
    this.incrementTooltip = 'Eins mehr',
    this.semanticsLabelBuilder,
  });

  @override
  State<NumberSpinner> createState() => _NumberSpinnerState();
}

class _NumberSpinnerState extends State<NumberSpinner> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.value.toString());
  }

  @override
  void didUpdateWidget(covariant NumberSpinner oldWidget) {
    super.didUpdateWidget(oldWidget);
    final current = int.tryParse(_ctrl.text);
    if (current != widget.value) {
      _ctrl.text = widget.value.toString();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _commitParsedValue() {
    final parsed = int.tryParse(_ctrl.text);
    final next = (parsed == null || parsed < widget.min) ? widget.min : parsed;
    if (next != widget.value) {
      widget.onChanged(next);
    }
    if (_ctrl.text != next.toString()) {
      _ctrl.text = next.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final label =
        widget.semanticsLabelBuilder?.call(widget.value) ??
        'Anzahl: ${widget.value}';
    return Semantics(
      label: label,
      child: Container(
        // 160 = 1 + 48 (minus) + 62 (number) + 48 (plus) + 1 border; 42 = 40 +
        // 2×1 border.
        height: 42,
        width: 160,
        decoration: BoxDecoration(
          border: Border.all(color: scheme.outline),
          borderRadius: BorderRadius.circular(4),
        ),
        child: ClipRRect(
          // Inner radius a touch smaller than the outer so segment backgrounds
          // don't overlap the outer border.
          borderRadius: BorderRadius.circular(3),
          child: Row(
            children: [
              _SpinnerSegment(
                icon: Icons.remove,
                tooltip: widget.decrementTooltip,
                side: _SegmentSide.left,
                onTap: widget.value > widget.min
                    ? () => widget.onChanged(widget.value - 1)
                    : null,
              ),
              SizedBox(
                width: 62,
                child: TextField(
                  controller: _ctrl,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    counterText: '',
                  ),
                  onChanged: (v) {
                    final parsed = int.tryParse(v);
                    if (parsed != null && parsed >= widget.min) {
                      widget.onChanged(parsed);
                    }
                  },
                  onEditingComplete: _commitParsedValue,
                  onSubmitted: (_) => _commitParsedValue(),
                  onTapOutside: (_) => _commitParsedValue(),
                ),
              ),
              _SpinnerSegment(
                icon: Icons.add,
                tooltip: widget.incrementTooltip,
                side: _SegmentSide.right,
                onTap: () => widget.onChanged(widget.value + 1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _SegmentSide { left, right }

/// Left or right segment of the [NumberSpinner]; [onTap] null → disabled look.
class _SpinnerSegment extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final _SegmentSide side;
  final VoidCallback? onTap;

  const _SpinnerSegment({
    required this.icon,
    required this.tooltip,
    required this.side,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final disabled = onTap == null;
    final iconColor = disabled
        ? scheme.onSurfaceVariant.withValues(alpha: 0.38)
        : scheme.onSurfaceVariant;
    final divider = BorderSide(color: scheme.outline);

    return Container(
      width: 48,
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        border: Border(
          right: side == _SegmentSide.left ? divider : BorderSide.none,
          left: side == _SegmentSide.right ? divider : BorderSide.none,
        ),
      ),
      // Without this wrapper VoiceOver reads only the label, not that this is a
      // button or its enabled state (Tooltip only partially maps to Semantics).
      child: Semantics(
        button: true,
        label: tooltip,
        enabled: !disabled,
        excludeSemantics: true,
        onTap: onTap,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Tooltip(
              message: tooltip,
              child: Center(child: Icon(icon, size: 24, color: iconColor)),
            ),
          ),
        ),
      ),
    );
  }
}
