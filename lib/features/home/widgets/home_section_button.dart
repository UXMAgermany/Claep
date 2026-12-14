import 'package:flutter/material.dart';
import 'package:claep/shared/widgets/text.dart';

class HomeSectionButton extends StatelessWidget {
  const HomeSectionButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: FilledButton(
        onPressed: onPressed,
        child: LabelLarge(text: label, color: colors.onPrimary),
      ),
    );
  }
}
