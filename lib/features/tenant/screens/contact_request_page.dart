import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/features/tenant/controllers/tenant_request_client.dart';
import 'package:claep/features/tenant/models/tenant_requests.dart';
import 'package:claep/features/tenant/widgets/request_success_view.dart';
import 'package:claep/features/tenant/widgets/request_text_field.dart';
import 'package:claep/router/controllers/app_router.gr.dart';
import 'package:claep/shared/extensions/snackbar_extension.dart';
import 'package:claep/shared/services/error_handler.dart';
import 'package:claep/shared/utils/validators.dart';
import 'package:claep/shared/widgets/create_page_app_bar.dart';
import 'package:claep/shared/widgets/discard_creation_dialog.dart';
import 'package:claep/shared/widgets/text.dart';

const _title = 'Kontakt aufnehmen';

/// „Kontakt aufnehmen“ (Figma 63941:88054): someone who wants CLÄP for their
/// Gemeinde gets in touch via the central CMS.
@RoutePage()
class ContactRequestPage extends ConsumerStatefulWidget {
  const ContactRequestPage({super.key});

  @override
  ConsumerState<ContactRequestPage> createState() => _ContactRequestPageState();
}

class _ContactRequestPageState extends ConsumerState<ContactRequestPage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _municipality = TextEditingController();
  final _message = TextEditingController();
  final _emailFocus = FocusNode();
  ContactArea? _area;
  bool _emailTouched = false;
  bool _submitting = false;
  bool _sent = false;

  List<TextEditingController> get _fields => [
    _name,
    _email,
    _municipality,
    _message,
  ];

  @override
  void initState() {
    super.initState();
    for (final controller in _fields) {
      controller.addListener(() => setState(() {}));
    }
    // The e-mail error waits until the field is left, not while typing.
    _emailFocus.addListener(() {
      if (!_emailFocus.hasFocus && _email.text.trim().isNotEmpty) {
        setState(() => _emailTouched = true);
      }
    });
  }

  @override
  void dispose() {
    for (final controller in _fields) {
      controller.dispose();
    }
    _emailFocus.dispose();
    super.dispose();
  }

  bool get _hasInput =>
      _area != null || _fields.any((c) => c.text.trim().isNotEmpty);

  bool get _emailValid => isValidEmail(_email.text);

  bool get _canSubmit =>
      _name.text.trim().isNotEmpty &&
      _emailValid &&
      _municipality.text.trim().isNotEmpty &&
      !_submitting;

  Future<void> _submit() async {
    setState(() => _submitting = true);
    try {
      await ref
          .read(tenantRequestClientProvider)
          .submitContactRequest(
            ContactRequest(
              name: _name.text,
              email: _email.text,
              municipality: _municipality.text,
              area: _area,
              message: _message.text,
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
    if (_hasInput &&
        !await confirmDiscard(
          context,
          title: 'Nachricht verwerfen?',
          message: 'Wenn du jetzt schließt, gehen deine Eingaben verloren.',
          discardLabel: 'Verwerfen',
        )) {
      return;
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    if (_sent) {
      return const RequestSuccessView(
        title: _title,
        headline: 'Deine Nachricht wurde gesendet.',
        message:
            'Danke! Wir melden uns bei dir, um deine Fragen zu klären und '
            'gemeinsam einzuschätzen, ob CLÄP zu deiner Gemeinde passt.',
      );
    }

    final theme = Theme.of(context);
    return PopScope(
      canPop: !_hasInput,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop || _submitting) return;
        await _handleClose();
      },
      child: Scaffold(
        backgroundColor: theme.colorScheme.surfaceBright,
        appBar: CreatePageAppBar(
          title: _title,
          onClose: _submitting ? null : _handleClose,
        ),
        body: SafeArea(
          top: false,
          // Tapping outside a field closes the keyboard; the message field is
          // multiline and the email keyboard on iOS has no close key.
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: () => FocusScope.of(context).unfocus(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const BodyMedium(
                  text:
                      'Stell uns deine Fragen oder nimm Kontakt auf, wenn du '
                      'CLÄP für deine Gemeinde einschätzen möchtest.',
                ),
                const SizedBox(height: 16),
                RequestTextField(
                  controller: _name,
                  label: 'Vor- und Nachname (Pflichtfeld)',
                  maxLength: 100,
                ),
                const SizedBox(height: 16),
                RequestTextField(
                  controller: _email,
                  focusNode: _emailFocus,
                  label: 'E-Mail-Adresse (Pflichtfeld)',
                  maxLength: 254,
                  keyboardType: TextInputType.emailAddress,
                  errorText: _emailTouched && !_emailValid
                      ? 'Bitte gib eine gültige E-Mail-Adresse ein.'
                      : null,
                ),
                const SizedBox(height: 16),
                RequestTextField(
                  controller: _municipality,
                  label: 'Gemeinde/Stadt (Pflichtfeld)',
                  maxLength: 100,
                ),
                const SizedBox(height: 16),
                Semantics(
                  header: true,
                  child: TitleMedium(
                    text: 'In welchem Bereich arbeitest du? (optional)',
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final area in ContactArea.values)
                      FilterChip(
                        label: Text(area.label),
                        selected: _area == area,
                        onSelected: (selected) =>
                            setState(() => _area = selected ? area : null),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                RequestTextField(
                  controller: _message,
                  label: 'Worum geht es? (optional)',
                  maxLength: 2000,
                  multiline: true,
                ),
                const SizedBox(height: 16),
                // Wording not final yet; to be agreed with the data protection
                // officer.
                BodySmall(
                  text:
                      'Mit dem Absenden stimmst du zu, dass wir deine Angaben '
                      'zur Bearbeitung deiner Anfrage speichern.',
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => context.router.push(PrivacyRoute()),
                    child: const Text('Mehr dazu in der Datenschutzerklärung'),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: FilledButton(
                    onPressed: _canSubmit ? _submit : null,
                    child: const Text('Nachricht senden'),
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
