import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:claep/shared/widgets/text.dart';

/// Blue intro above the Gemeinde list (Figma 63919:83681): CLÄP logo,
/// „Deine Jugendapp“ and the brand shapes. Callers paint the blue behind it
/// and wrap it in the light theme, so the white text keeps its contrast in
/// dark mode as well.
class TenantSelectionHeader extends StatelessWidget {
  const TenantSelectionHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final onPrimary = Theme.of(context).colorScheme.onPrimary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 64,
          child: Center(
            child: SvgPicture.asset(
              'assets/banners/logo_claep.svg',
              height: 40,
              colorFilter: ColorFilter.mode(onPrimary, BlendMode.srcIn),
              semanticsLabel: 'CLÄP',
            ),
          ),
        ),
        const SizedBox(height: 16),
        // At least the Figma height; grows with larger text sizes.
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 170),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Positions and angles from Figma, relative to the 375 × 170
              // intro box; the shapes may reach past it.
              const _Shape(
                'onboarding_shape_top_right',
                left: null,
                right: -50,
                top: -108,
                width: 105.9,
                height: 44.6,
                degrees: -45,
              ),
              const _Shape(
                'onboarding_shape_top_left',
                left: -23,
                top: -77,
                width: 74.3,
                height: 71.6,
                degrees: 24.86,
              ),
              const _Shape(
                'onboarding_shape_bottom_right',
                left: null,
                right: -42,
                top: 95,
                width: 101.3,
                height: 98.4,
                degrees: -59.06,
              ),
              const _Shape(
                'onboarding_shape_bottom_left',
                left: -57,
                top: 93,
                width: 110.9,
                height: 112.2,
                degrees: -21.46,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 6, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: HeadlineLargeEmphasized(
                        text: 'Deine Jugendapp',
                        textAlign: TextAlign.center,
                        color: onPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Mit CLÄP weißt du immer Bescheid, was in deiner '
                      'Gemeinde los ist. Mach mit!',
                      textAlign: TextAlign.center,
                      style: Theme.of(
                        context,
                      ).textTheme.titleMedium?.copyWith(color: onPrimary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Shape extends StatelessWidget {
  const _Shape(
    this.name, {
    required this.left,
    this.right,
    required this.top,
    required this.width,
    required this.height,
    required this.degrees,
  });

  final String name;
  final double? left;
  final double? right;
  final double top;
  final double width;
  final double height;
  final double degrees;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      right: right,
      top: top,
      child: ExcludeSemantics(
        child: Transform.rotate(
          angle: degrees * math.pi / 180,
          child: SvgPicture.asset(
            'assets/banners/$name.svg',
            width: width,
            height: height,
          ),
        ),
      ),
    );
  }
}
