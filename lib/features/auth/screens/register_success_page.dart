import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:claep/features/auth/models/verification_texts.dart';
import 'package:claep/shared/extensions/padding_extension.dart';
import 'package:claep/router/controllers/app_router.gr.dart';
import 'package:claep/shared/widgets/pattern_aware_scaffold.dart';
import 'package:claep/shared/widgets/text.dart';

@RoutePage()
class RegisterSuccessPage extends StatelessWidget {
  const RegisterSuccessPage({super.key});

  void _navigateToStart(BuildContext context) {
    context.router.replaceAll([
      MainRoute(
        children: [
          ProfileNavigationRoute(children: [AuthRoute()]),
        ],
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _navigateToStart(context);
      },
      child: PatternAwareScaffold(
        body: Stack(
          children: [
            // Decorative SVG - Top left
            Positioned(
              left: 0,
              top: 80,
              child: SvgPicture.asset(
                'assets/banners/circle.svg',
                width: 186,
                height: 186,
                colorFilter: ColorFilter.mode(
                  Theme.of(context).colorScheme.primaryContainer,
                  BlendMode.srcIn,
                ),
              ),
            ),
            // Decorative SVG - Bottom right
            Positioned(
              right: 8,
              top: 56,
              child: Opacity(
                opacity: isDark ? 0.3 : 1.0,
                child: SvgPicture.asset(
                  'assets/banners/star_blue.svg',
                  width: 130,
                  height: 130,
                  colorFilter: ColorFilter.mode(
                    Theme.of(context).colorScheme.secondaryContainer,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
            SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 40),
                    // Title
                    Center(
                      child: Column(
                        children: [
                          HeadlineMediumEmphasized(
                            text: 'CLÄP',
                            textAlign: TextAlign.center,
                          ),
                          HeadlineMediumEmphasized(
                            text: 'Das hat geklappt!',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    Text(
                      'Stabil, du hast es geschafft und bist registriert! '
                      '$kVerificationRequiredText',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 24),
                    TitleMedium(text: kVerificationWhyTitle),
                    const SizedBox(height: 8),
                    Text(
                      kVerificationWhyText,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 32),
                    // Button
                    Center(
                      child: TextButton(
                        onPressed: () => _navigateToStart(context),
                        child: Text(
                          'Zur Startseite',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ).withPaddingX(16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
