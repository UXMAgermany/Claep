import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/features/tenant/controllers/tenant_switch_service.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/shared/widgets/app_restart_scope.dart';
import 'package:claep/shared/widgets/text.dart';

/// Confirmation after picking another Gemeinde: only now the current one is
/// left, so backing out of the selection changes nothing.
class SwitchTenantDialog extends ConsumerStatefulWidget {
  const SwitchTenantDialog({super.key, required this.target});

  final TenantConfig target;

  static Future<void> show(BuildContext context, TenantConfig target) =>
      showDialog<void>(
        context: context,
        builder: (_) => SwitchTenantDialog(target: target),
      );

  @override
  ConsumerState<SwitchTenantDialog> createState() => _SwitchTenantDialogState();
}

class _SwitchTenantDialogState extends ConsumerState<SwitchTenantDialog> {
  bool _isLoading = false;
  String? _error;

  Future<void> _handleSwitch() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await ref.read(tenantSwitchServiceProvider).switchTo(widget.target);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'Das hat nicht geklappt. Versuch es bitte noch mal.';
      });
      return;
    }
    if (!mounted) return;
    AppRestartScope.restart(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: HeadlineSmall(text: 'Zu „${widget.target.name}“ wechseln?'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BodyMedium(
              text:
                  'Du verlässt deine alte Gemeinde und wirst abgemeldet. '
                  'Solange du abgemeldet bist, erhältst du keine '
                  'Benachrichtigungen mehr von CLÄP.\n\n'
                  'Für eine andere Gemeinde brauchst du ein eigenes Konto.',
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Semantics(
                  liveRegion: true,
                  child: ErrorText(text: _error!),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: const Text('Abbrechen'),
        ),
        FilledButton(
          onPressed: _isLoading ? null : _handleSwitch,
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    semanticsLabel: 'Gemeinde wird gewechselt',
                  ),
                )
              : const Text('Wechseln'),
        ),
      ],
    );
  }
}
