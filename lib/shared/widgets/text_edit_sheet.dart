import 'package:flutter/material.dart';
import 'package:claep/shared/widgets/claep_bottom_sheet_scaffold.dart';

/// Generic "one text field + save" bottom sheet with the app's edit-sheet
/// standards (trim-on-blur, save gated on change/non-empty). Domain logic is
/// the caller's `onSave`.
class TextEditSheet extends StatefulWidget {
  final String title;
  final String? hint;
  final String label;
  final String initialValue;
  final int? maxLength;
  final int maxLines;
  final TextInputType? keyboardType;

  /// Gets the trimmed value; a non-null return shows a success snackbar after pop.
  final Future<String?> Function(String value) onSave;

  /// When true (default), save stays disabled while the trimmed value equals
  /// [initialValue].
  final bool requireChange;

  /// When `true` (default): save stays disabled for an empty trimmed value.
  final bool requireNonEmpty;

  const TextEditSheet({
    super.key,
    required this.title,
    required this.label,
    required this.initialValue,
    required this.onSave,
    this.hint,
    this.maxLength,
    this.maxLines = 1,
    this.keyboardType,
    this.requireChange = true,
    this.requireNonEmpty = true,
  });

  @override
  State<TextEditSheet> createState() => _TextEditSheetState();
}

class _TextEditSheetState extends State<TextEditSheet> {
  late final TextEditingController _controller;
  final FocusNode _focus = FocusNode();
  late String _current;

  @override
  void initState() {
    super.initState();
    _current = widget.initialValue;
    _controller = TextEditingController(text: widget.initialValue);
    _focus.addListener(() {
      if (!_focus.hasFocus) {
        _controller.text = _controller.text.trim();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  bool get _canSave {
    final trimmed = _current.trim();
    if (widget.requireNonEmpty && trimmed.isEmpty) return false;
    if (widget.requireChange && trimmed == widget.initialValue) return false;
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return ClaepBottomSheetScaffold(
      title: widget.title,
      hint: widget.hint,
      canSave: _canSave,
      onSave: () => widget.onSave(_current.trim()),
      child: TextFormField(
        controller: _controller,
        focusNode: _focus,
        maxLength: widget.maxLength,
        maxLines: widget.maxLines,
        keyboardType: widget.keyboardType,
        onChanged: (value) => setState(() => _current = value),
        decoration: InputDecoration(
          labelText: widget.label,
          alignLabelWithHint: widget.maxLines > 1,
        ),
      ),
    );
  }
}
