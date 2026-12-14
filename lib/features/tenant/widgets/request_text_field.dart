import 'package:flutter/material.dart';

/// Outlined field of the request forms. The length limit matches the CMS
/// but shows no counter, as in Figma.
class RequestTextField extends StatelessWidget {
  const RequestTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.maxLength,
    this.multiline = false,
    this.keyboardType,
    this.focusNode,
    this.errorText,
  });

  final TextEditingController controller;
  final String label;
  final int maxLength;
  final bool multiline;
  final TextInputType? keyboardType;
  final FocusNode? focusNode;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      maxLength: maxLength,
      keyboardType:
          keyboardType ?? (multiline ? TextInputType.multiline : null),
      minLines: multiline ? 3 : 1,
      maxLines: multiline ? 6 : 1,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        labelText: label,
        alignLabelWithHint: multiline,
        border: const OutlineInputBorder(),
        counterText: '',
        errorText: errorText,
      ),
    );
  }
}
