import 'package:flutter/material.dart';

/// Tappable field showing an optional [DateTime]; triggers [onTap] to pick.
class DatePickerField extends StatelessWidget {
  final String label;
  final DateTime? value;
  final VoidCallback onTap;

  const DatePickerField({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
  });

  String _format(DateTime dt) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(dt.day)}.${two(dt.month)}.${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final dt = value;
    return Semantics(
      label: dt == null
          ? '$label auswählen'
          : '$label: ${_format(dt)}, antippen zum Ändern',
      button: true,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: InputDecorator(
          isEmpty: dt == null,
          decoration: InputDecoration(
            labelText: label,
            suffixIcon: const Icon(Icons.insert_invitation),
          ),
          child: Text(dt == null ? '' : _format(dt)),
        ),
      ),
    );
  }
}
