import 'dart:math';

/// Shapes per screen in the base drawing `assets/backgrounds/muster.svg`,
/// the finest step.
const _baseShapes = 289;

/// Size steps of the background pattern. All steps render the same drawing,
/// zoomed in so that the screen shows the given number of shapes.
enum PatternSize {
  extraSmall(289, 'Extra kleines Muster'),
  small(57, 'Kleines Muster'),
  large(12, 'Großes Muster');

  const PatternSize(this.shapes, this.label);

  final int shapes;
  final String label;

  double get zoom => sqrt(_baseShapes / shapes);
}

/// Palette-neutral slots; colors and screen-reader names come from
/// `PatternColors` of the current theme.
enum PatternVariant { primary, secondary, tertiary, extended, neutral }

/// A selected background pattern. Colors come from the theme, so the
/// brightness is not part of the selection.
class BackgroundPattern {
  final PatternSize size;
  final PatternVariant variant;

  const BackgroundPattern(this.size, this.variant);

  /// Stored value, e.g. `large_primary`.
  String get key => '${size.name}_${variant.name}';

  /// Parses a stored [key]; returns null for unknown or legacy values.
  static BackgroundPattern? fromKey(String? key) {
    final parts = key?.split('_');
    if (parts == null || parts.length != 2) return null;
    final size = PatternSize.values.asNameMap()[parts[0]];
    final variant = PatternVariant.values.asNameMap()[parts[1]];
    if (size == null || variant == null) return null;
    return BackgroundPattern(size, variant);
  }

  @override
  bool operator ==(Object other) =>
      other is BackgroundPattern &&
      other.size == size &&
      other.variant == variant;

  @override
  int get hashCode => Object.hash(size, variant);
}
