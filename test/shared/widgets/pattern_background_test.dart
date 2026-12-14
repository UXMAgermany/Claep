import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/shared/models/background_pattern.dart';
import 'package:claep/shared/theme/pattern_colors.dart';
import 'package:claep/shared/widgets/pattern_background.dart';

const _assetGround = Color(0xFFCFDBF9);
const _assetShapes = Color(0xFFB9C9F9);

Future<ColorMapper> _pumpMapper(
  WidgetTester tester,
  BackgroundPattern pattern,
) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(extensions: const [PatternColors.claepLight]),
      home: PatternBackground(pattern: pattern),
    ),
  );
  final picture = tester.widget<SvgPicture>(find.byType(SvgPicture));
  return (picture.bytesLoader as SvgAssetLoader).colorMapper!;
}

void main() {
  test('asset carries both placeholder colors as fill attributes', () {
    // flutter_svg ignores <style> blocks, so colors must sit on the shapes.
    final svg = File('assets/backgrounds/muster.svg').readAsStringSync();

    expect(svg, isNot(contains('<style')));
    expect(svg, contains('fill="#CFDBF9"'));
    expect(svg, contains('fill="#B9C9F9"'));
  });

  testWidgets('replaces the asset colors with the theme palette', (
    tester,
  ) async {
    final mapper = await _pumpMapper(
      tester,
      const BackgroundPattern(PatternSize.small, PatternVariant.secondary),
    );

    final secondary = PatternColors.claepLight.secondary;
    expect(
      mapper.substitute(null, 'path', 'fill', _assetGround),
      secondary.ground,
    );
    expect(
      mapper.substitute(null, 'path', 'fill', _assetShapes),
      secondary.shapes,
    );
    expect(mapper.substitute(null, 'rect', 'fill', Colors.white), Colors.white);
  });

  testWidgets('zooms the drawing by the size step', (tester) async {
    await _pumpMapper(
      tester,
      const BackgroundPattern(PatternSize.large, PatternVariant.primary),
    );

    final transform = tester.widget<Transform>(
      find.descendant(
        of: find.byType(PatternBackground),
        matching: find.byType(Transform),
      ),
    );
    expect(
      transform.transform.getMaxScaleOnAxis(),
      closeTo(PatternSize.large.zoom, 0.001),
    );
  });
}
