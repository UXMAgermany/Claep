import 'package:flutter/material.dart';
import 'package:claep/shared/widgets/claep_bottom_sheet.dart';
import 'package:claep/shared/widgets/text.dart';

/// Confirmation shown before leaving a half-filled creation wizard (Figma
/// 61711-63839). Callers show it only when the form actually has input (see
/// each wizard's `hasInput`).
Future<bool> confirmDiscardCreation(BuildContext context) => confirmDiscard(
  context,
  title: 'Erstellung abbrechen?',
  message:
      'Wenn du die Erstellung jetzt abbrichst, gehen deine '
      'bisherigen Eingaben verloren.',
  discardLabel: 'Erstellung abbrechen',
);

/// Bottom sheet asking before typed input is thrown away. Returns true when
/// the user chose to discard; a scrim tap or "Weiter bearbeiten" keeps
/// editing.
Future<bool> confirmDiscard(
  BuildContext context, {
  required String title,
  required String message,
  required String discardLabel,
}) async {
  final result = await showClaepBottomSheet<bool>(
    context: context,
    builder: (sheetContext) {
      final colors = Theme.of(sheetContext).colorScheme;
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ExcludeSemantics(
              child: Center(
                child: Icon(
                  Icons.remove_rounded,
                  size: 32,
                  color: colors.outline,
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: TitleMedium(text: title),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => Navigator.of(sheetContext).pop(false),
                  child: LabelLarge(
                    text: 'Weiter bearbeiten',
                    color: colors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            BodyMedium(text: message, color: colors.onSurfaceVariant),
            const SizedBox(height: 16),
            Center(
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: colors.primary),
                onPressed: () => Navigator.of(sheetContext).pop(true),
                child: Text(discardLabel),
              ),
            ),
          ],
        ),
      );
    },
  );
  return result ?? false;
}
