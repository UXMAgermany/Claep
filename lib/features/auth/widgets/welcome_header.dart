import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:claep/features/tenant/controllers/tenant_theme_provider.dart';
import 'package:claep/router/controllers/app_router.gr.dart';
import 'package:claep/shared/widgets/text.dart';

class WelcomeHeader extends ConsumerWidget {
  static const double height = 187;

  const WelcomeHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Theme(
      data: ref.watch(tenantThemeProvider).light,
      child: Container(
        width: double.infinity,
        height: height,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryFixed,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              top: -32,
              child: SvgPicture.asset(
                'assets/banners/star_left.svg',
                width: 106,
                height: 106,
              ),
            ),
            Positioned(
              left: 0,
              bottom: 32,
              child: SvgPicture.asset(
                'assets/banners/ring_left.svg',
                width: 80,
                height: 80,
              ),
            ),
            Positioned(
              right: 0,
              bottom: 42,
              child: SvgPicture.asset(
                'assets/banners/star_right.svg',
                width: 120,
                height: 120,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    'assets/banners/logo_claep.svg',
                    height: 51,
                  ),
                  SizedBox(height: 24),
                  Center(
                    child: FilledButton(
                      // Der Header steht selbst auf `primaryFixed`; ein Button
                      // in `primary` wäre darauf unsichtbar. Weiße Fläche mit
                      // Schrift in `primaryFixed`; der Kontrasttest der Palette
                      // sichert ≥ 4,5:1 in beide Richtungen.
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        minimumSize: const Size(100, 32),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        context.router.root.push(const RegisterRoute());
                      },
                      child: LabelLarge(
                        text: 'Registrieren',
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Center(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(100, 32),
                        side: const BorderSide(color: Colors.white),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        context.router.root.push(const LoginRoute());
                      },
                      // White on the palette's `primaryFixed`; the palette
                      // contrast test guarantees >= 4.5:1, so AA is met at any
                      // size. Label Large as in Figma.
                      child: LabelLarge(text: 'Einloggen', color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
