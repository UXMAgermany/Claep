import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';
import 'package:claep/shared/widgets/login_required_dialog.dart';

/// Title of the demo notice dialog.
const String kDemoNotice = 'Nur in echten Gemeinden verfügbar';

/// Description of the demo notice dialog.
const String kDemoNoticeDescription =
    'Im Demo-Modus kannst du CLÄP ansehen und ausprobieren. Aktionen wie '
    'Abstimmen oder Kommentieren sind deaktiviert.';

/// Screen reader suffix of locked elements, e.g. „Merken, Taste, in der Demo
/// nicht verfügbar".
const String kDemoLockedHint = 'in der Demo nicht verfügbar';

Future<void> showDemoNotice(BuildContext context) =>
    LoginRequiredDialog.show(
      context,
      message: kDemoNotice,
      description: kDemoNoticeDescription,
    );

/// Locks [child] for the demo guest: it stays visible and focusable, a tap
/// shows the demo notice instead of the child's action. For everyone else
/// [child] is returned unchanged.
///
/// [label] names the element for screen readers when [child] has no text or
/// tooltip of its own (e.g. an icon-only button). With [excludeSemantics] only
/// [label] is announced, e.g. so a text field isn't read as editable.
class DemoLocked extends ConsumerWidget {
  const DemoLocked({
    super.key,
    this.label,
    this.excludeSemantics = false,
    required this.child,
  });

  final String? label;
  final bool excludeSemantics;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(demoGuestProvider)) return child;

    void notify() => showDemoNotice(context);

    // AbsorbPointer also blocks the semantic actions of [child], so a screen
    // reader's double tap only reaches [notify]. `enabled` wins over a
    // disabled child when merging: the element does react (with the notice).
    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: true,
        label: label,
        hint: kDemoLockedHint,
        onTap: notify,
        excludeSemantics: excludeSemantics,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: notify,
          child: AbsorbPointer(child: child),
        ),
      ),
    );
  }
}
