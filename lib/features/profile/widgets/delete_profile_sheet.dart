import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/features/auth/controllers/auth_provider.dart';
import 'package:claep/shared/models/app_exception.dart';
import 'package:claep/shared/services/error_handler.dart';
import 'package:claep/shared/widgets/text.dart';

/// Confirms deleting the own account with the password (issue #35). Errors,
/// e.g. a wrong password, show at the field and keep the sheet open;
/// [onDeleted] runs once the account is gone and the session is cleared.
class DeleteProfileSheet extends ConsumerStatefulWidget {
  const DeleteProfileSheet({super.key, required this.onDeleted});

  final VoidCallback onDeleted;

  @override
  ConsumerState<DeleteProfileSheet> createState() => _DeleteProfileSheetState();
}

class _DeleteProfileSheetState extends ConsumerState<DeleteProfileSheet> {
  final _password = TextEditingController();
  bool _obscure = true;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _password.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  bool get _canDelete => _password.text.isNotEmpty && !_isLoading;

  Future<void> _handleDelete() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await ref.read(authProvider.notifier).deleteProfile(_password.text);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = e is AppException ? e.message : ErrorHandler.parseError(e);
      });
      return;
    }
    if (!mounted) return;
    widget.onDeleted();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: Center(
              child: Icon(Icons.remove_rounded, size: 32, color: colors.outline),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: TitleMedium(text: 'Profil löschen?'),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: _isLoading ? null : () => Navigator.pop(context),
                child: LabelLarge(text: 'Abbrechen', color: colors.primary),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TitleSmall(
            text: 'Real Talk! Willst du wirklich dein Profil löschen und deine '
                'Möglichkeit auf Beteiligung verspielen?\n\n'
                'Alle persönlichen Daten werden endgültig gelöscht, auch deine '
                'Stimmen, Zusagen und Abzeichen. Deine Kommentare bleiben '
                'stehen, aber ohne deinen Namen.',
            color: colors.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _password,
            obscureText: _obscure,
            enabled: !_isLoading,
            autocorrect: false,
            enableSuggestions: false,
            autofillHints: const [AutofillHints.password],
            onSubmitted: (_) => _canDelete ? _handleDelete() : null,
            decoration: InputDecoration(
              labelText: 'Passwort',
              helperText: 'Zur Bestätigung gib dein Passwort ein.',
              errorText: _error,
              suffixIcon: IconButton(
                tooltip: _obscure ? 'Passwort anzeigen' : 'Passwort verbergen',
                icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: colors.error),
              onPressed: _canDelete ? _handleDelete : null,
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        semanticsLabel: 'Profil wird gelöscht',
                      ),
                    )
                  : const Text('Profil löschen'),
            ),
          ),
        ],
      ),
    );
  }
}
