import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:claep/shared/models/background_pattern.dart';
import 'package:claep/shared/theme/pattern_colors.dart';

const _patternAsset = 'assets/backgrounds/muster.svg';

// Placeholder colors of the exported drawing, replaced by the theme palette.
const _assetGround = Color(0xFFCFDBF9);
const _assetShapes = Color(0xFFB9C9F9);

/// Paints [pattern] filling its parent, colored from [PatternColors] of the
/// current theme.
class PatternBackground extends StatelessWidget {
  final BackgroundPattern pattern;

  const PatternBackground({super.key, required this.pattern});

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(
      context,
    ).extension<PatternColors>()!.byVariant(pattern.variant);

    // Zooming from the top-left corner matches shrinking the viewBox.
    return ClipRect(
      child: Transform.scale(
        scale: pattern.size.zoom,
        alignment: Alignment.topLeft,
        child: SvgPicture.asset(
          _patternAsset,
          fit: BoxFit.cover,
          alignment: Alignment.topLeft,
          colorMapper: _PaletteColorMapper(palette),
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}

/// Swaps the asset's two placeholder colors for [palette]. Equality is part
/// of flutter_svg's cache key, so each palette is parsed once.
@immutable
class _PaletteColorMapper extends ColorMapper {
  const _PaletteColorMapper(this.palette);

  final PatternPalette palette;

  @override
  Color substitute(
    String? id,
    String elementName,
    String attributeName,
    Color color,
  ) {
    if (color == _assetGround) return palette.ground;
    if (color == _assetShapes) return palette.shapes;
    return color;
  }

  @override
  bool operator ==(Object other) =>
      other is _PaletteColorMapper && other.palette == palette;

  @override
  int get hashCode => palette.hashCode;
}
