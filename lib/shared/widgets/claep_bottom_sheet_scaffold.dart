import 'package:flutter/material.dart';
import 'package:claep/shared/extensions/snackbar_extension.dart';
import 'package:claep/shared/models/app_exception.dart';
import 'package:claep/shared/services/error_handler.dart';
import 'package:claep/shared/widgets/text.dart';

/// Bottom sheet with the app's standard chrome (drag handle, title + cancel,
/// content, inline error, save button). Handles the `_saving` lifecycle and
/// inline errors; domain logic stays in the sheet via [onSave].
class ClaepBottomSheetScaffold extends StatefulWidget {
  final String title;

  /// Optional hint text under the header.
  final String? hint;

  final Widget child;

  /// Called on save. A non-null `String?` shows a success snackbar after pop();
  /// `null` just pops. A thrown exception becomes an inline error
  /// ([AppException.message] preferred).
  final Future<String?> Function() onSave;

  /// Whether the save button may be enabled (combined with the internal
  /// `!_saving` check).
  final bool canSave;

  final String saveLabel;
  final String cancelLabel;

  const ClaepBottomSheetScaffold({
    super.key,
    required this.title,
    required this.child,
    required this.onSave,
    required this.canSave,
    this.hint,
    this.saveLabel = 'Speichern',
    this.cancelLabel = 'Abbrechen',
  });

  @override
  State<ClaepBottomSheetScaffold> createState() => _ClaepBottomSheetScaffoldState();
}

class _ClaepBottomSheetScaffoldState extends State<ClaepBottomSheetScaffold> {
  bool _saving = false;
  String? _inlineError;

  Future<void> _handleSave() async {
    if (_saving || !widget.canSave) return;
    setState(() {
      _saving = true;
      _inlineError = null;
    });
    try {
      final successMessage = await widget.onSave();
      if (!mounted) return;
      Navigator.of(context).pop();
      if (successMessage != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!context.mounted) return;
          context.showAppSnackbar(successMessage);
        });
      }
    } catch (e) {
      if (!mounted) return;
      // AppException already carries a user-friendly message; otherwise let
      // ErrorHandler filter it.
      final msg = e is AppException ? e.message : ErrorHandler.parseError(e);
      setState(() {
        _saving = false;
        _inlineError = msg;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Icon(
                Icons.remove_rounded,
                size: 32,
                color: colors.outline,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: TitleMedium(text: widget.title)),
                const SizedBox(width: 8),
                TextButton(
                  onPressed:
                      _saving ? null : () => Navigator.of(context).pop(),
                  child: LabelLarge(
                    text: widget.cancelLabel,
                    color: colors.primary,
                  ),
                ),
              ],
            ),
            if (widget.hint != null) ...[
              const SizedBox(height: 16),
              TitleSmall(
                text: widget.hint!,
                color: colors.onSurfaceVariant,
              ),
            ],
            const SizedBox(height: 16),
            AbsorbPointer(
              absorbing: _saving,
              child: Opacity(
                opacity: _saving ? 0.6 : 1,
                child: widget.child,
              ),
            ),
            const SizedBox(height: 16),
            if (_inlineError != null) ...[
              ErrorText(text: _inlineError!),
              const SizedBox(height: 8),
            ],
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: colors.primary,
              ),
              onPressed:
                  (_saving || !widget.canSave) ? null : _handleSave,
              child: _saving
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colors.onPrimary,
                      ),
                    )
                  : Text(widget.saveLabel),
            ),
          ],
        ),
      ),
    );
  }
}
