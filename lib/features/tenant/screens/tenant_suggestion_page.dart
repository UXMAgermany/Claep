import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/features/tenant/controllers/tenant_request_client.dart';
import 'package:claep/features/tenant/models/tenant_requests.dart';
import 'package:claep/features/tenant/widgets/request_success_view.dart';
import 'package:claep/features/tenant/widgets/request_text_field.dart';
import 'package:claep/shared/extensions/snackbar_extension.dart';
import 'package:claep/shared/services/error_handler.dart';
import 'package:claep/shared/widgets/create_page_app_bar.dart';
import 'package:claep/shared/widgets/discard_creation_dialog.dart';
import 'package:claep/shared/widgets/text.dart';

const _title = 'Gemeinde vorschlagen';

/// „Gemeinde vorschlagen“ (Figma 63941:87845): a Gemeinde where CLÄP is
/// missing, sent to the central CMS.
@RoutePage()
class TenantSuggestionPage extends ConsumerStatefulWidget {
  const TenantSuggestionPage({super.key});

  @override
  ConsumerState<TenantSuggestionPage> createState() =>
      _TenantSuggestionPageState();
}

class _TenantSuggestionPageState extends ConsumerState<TenantSuggestionPage> {
  final _name = TextEditingController();
  final _region = TextEditingController();
  final _reason = TextEditingController();
  bool _submitting = false;
  bool _sent = false;

  @override
  void initState() {
    super.initState();
    for (final controller in [_name, _region, _reason]) {
      controller.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _region.dispose();
    _reason.dispose();
    super.dispose();
  }

  bool get _hasInput => [
    _name,
    _region,
    _reason,
  ].any((controller) => controller.text.trim().isNotEmpty);

  bool get _canSubmit => _name.text.trim().isNotEmpty && !_submitting;

  Future<void> _submit() async {
    setState(() => _submitting = true);
    try {
      await ref
          .read(tenantRequestClientProvider)
          .submitSuggestion(
            TenantSuggestion(
              name: _name.text,
              region: _region.text,
              reason: _reason.text,
            ),
          );
      if (mounted) setState(() => _sent = true);
    } catch (e) {
      if (mounted) context.showAppSnackbar(ErrorHandler.parseError(e));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  /// Asks before throwing away input, then pops.
  Future<void> _handleClose() async {
    if (_hasInput && !await _confirmDiscard()) return;
    if (mounted) Navigator.of(context).pop();
  }

  Future<bool> _confirmDiscard() => confirmDiscard(
    context,
    title: 'Nachricht verwerfen?',
    message: 'Wenn du jetzt schließt, gehen deine Eingaben verloren.',
    discardLabel: 'Verwerfen',
  );

  @override
  Widget build(BuildContext context) {
    if (_sent) {
      return const RequestSuccessView(
        title: _title,
        headline: 'Dein Vorschlag wurde gesendet.',
        message:
            'Danke! Wir haben deine Gemeinde gespeichert. Dein Vorschlag '
            'hilft uns einzuschätzen, wo Interesse an CLÄP besteht.',
      );
    }

    return PopScope(
      canPop: !_hasInput,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop || _submitting) return;
        await _handleClose();
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surfaceBright,
        appBar: CreatePageAppBar(
          title: _title,
          onClose: _submitting ? null : _handleClose,
        ),
        body: SafeArea(
          top: false,
          // Tapping outside a field closes the keyboard; the reason field is
          // multiline, so its return key adds a line instead.
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: () => FocusScope.of(context).unfocus(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const BodyMedium(
                  text:
                      'Sag uns, wo du CLÄP gern nutzen würdest. Dein '
                      'Vorschlag hilft uns zu sehen, wo Interesse besteht.',
                ),
                const SizedBox(height: 16),
                RequestTextField(
                  controller: _name,
                  label: 'Gemeinde/Stadt (Pflichtfeld)',
                  maxLength: 100,
                ),
                const SizedBox(height: 16),
                RequestTextField(
                  controller: _region,
                  label: 'Bundesland oder Region (optional)',
                  maxLength: 100,
                ),
                const SizedBox(height: 16),
                RequestTextField(
                  controller: _reason,
                  label: 'Warum wünschst du dir CLÄP dort? (optional)',
                  maxLength: 2000,
                  multiline: true,
                ),
                const SizedBox(height: 16),
                Center(
                  child: FilledButton(
                    onPressed: _canSubmit ? _submit : null,
                    child: const Text('Vorschlag absenden'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
