import 'package:flutter/material.dart';
import 'package:markdown_widget/markdown_widget.dart';

MarkdownConfig getMarkdownConfig(BuildContext context) {
  final theme = Theme.of(context);
  final textTheme = theme.textTheme;
  final colorScheme = theme.colorScheme;

  return MarkdownConfig(
    configs: [
      PConfig(textStyle: textTheme.bodyLarge!.copyWith(
        color: colorScheme.onSurface,
      )),
      _H1Config(style: textTheme.headlineLarge!.copyWith(
        color: colorScheme.onSurface,
      )),
      _H2Config(style: textTheme.headlineMedium!.copyWith(
        color: colorScheme.onSurface,
      )),
      _H3Config(style: textTheme.headlineSmall!.copyWith(
        color: colorScheme.onSurface,
      )),
      // Lists: marker deliberately the same size as a paragraph.
      ListConfig(
        marker: (isOrdered, depth, index) {
          return Container(
            margin: const EdgeInsets.only(right: 8),
            child: Text(
              isOrdered ? '${index + 1}.' : '•',
              style: textTheme.bodyLarge!.copyWith(
                color: colorScheme.onSurface,
              ),
            ),
          );
        },
      ),
      LinkConfig(
        style: textTheme.bodyLarge!.copyWith(
          color: colorScheme.primary,
          decoration: TextDecoration.underline,
        ),
      ),
    ],
  );
}

// markdown_widget draws a divider under H1–H3 by default; the design has none.
class _H1Config extends H1Config {
  const _H1Config({required super.style});

  @override
  HeadingDivider? get divider => null;
}

class _H2Config extends H2Config {
  const _H2Config({required super.style});

  @override
  HeadingDivider? get divider => null;
}

class _H3Config extends H3Config {
  const _H3Config({required super.style});

  @override
  HeadingDivider? get divider => null;
}
