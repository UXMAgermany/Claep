import 'dart:math' as math;

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:claep/features/auth/controllers/hidden_login_trigger.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';
import 'package:claep/router/controllers/app_router.gr.dart';
import 'package:claep/router/models/navigation_entry.dart';
import 'package:claep/router/screens/main_page.dart';
import 'package:claep/shared/controllers/scroll_controller_provider.dart';
import 'package:claep/shared/widgets/text.dart';
import 'package:claep/shared/theme/extra_colors.dart';

/// Shown to the demo guest instead of the register and login buttons.
const String kDemoProfileText =
    'Du befindest dich im Demo-Modus von CLÄP. Registrieren oder einloggen ist '
    'daher nicht möglich.';

@RoutePage()
class AuthPage extends ConsumerStatefulWidget {
  const AuthPage({super.key});

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  final ScrollController _scrollController = ScrollController();
  late final int _tabIndex = tabIndexOf(NavigationElement.profile);
  bool _isRegistered = false;
  final _hiddenLogin = HiddenLoginTrigger();

  @override
  void initState() {
    super.initState();
    // AuthPage renders inside the Profile tab when the user is logged out.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref
            .read(scrollControllerProvider.notifier)
            .registerController(_tabIndex, _scrollController);
        _isRegistered = true;
      }
    });
  }

  @override
  void dispose() {
    if (_isRegistered) {
      try {
        ref
            .read(scrollControllerProvider.notifier)
            .unregisterController(_tabIndex, _scrollController);
      } catch (_) {
        // Widget already disposed, skip unregistration
      }
    }
    _scrollController.dispose();
    super.dispose();
  }

  // Hidden login of the demo Gemeinde, for presentations and content admins.
  void _onLogoTap() {
    if (_hiddenLogin.registerTap()) {
      context.router.root.push(const LoginRoute());
    }
  }

  Widget _buildLogo(BuildContext context, {required bool isDemoGuest}) {
    final logo = SvgPicture.asset(
      'assets/banners/logo_claep.svg',
      width: 223,
      colorFilter: ColorFilter.mode(
        Theme.of(context).extension<ExtraColors>()!.bannerLogoFg,
        BlendMode.srcIn,
      ),
    );
    if (!isDemoGuest) return logo;
    // A button for screen readers, without a hint on the gesture.
    return Semantics(
      button: true,
      label: 'CLÄP',
      child: GestureDetector(onTap: _onLogoTap, child: logo),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDemoGuest = ref.watch(demoGuestProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final descriptionStyle = Theme.of(context).textTheme.titleSmall;
    void selectTenant() =>
        context.router.root.push(const TenantSelectionRoute());

    return Stack(
      children: [
        // Decorative shapes; offsets from the Figma frame, top measured from
        // the bottom of the app bar.
        Positioned(
          left: 0,
          top: 23,
          child: SvgPicture.asset(
            'assets/banners/double_ellipse.svg',
            colorFilter: ColorFilter.mode(
              colorScheme.primaryContainer,
              BlendMode.srcIn,
            ),
          ),
        ),
        Positioned(
          right: -42,
          top: 119,
          child: SizedBox.square(
            dimension: 196,
            child: Center(
              child: Transform.rotate(
                angle: 148.64 * math.pi / 180,
                child: SvgPicture.asset(
                  'assets/banners/ring_blue.svg',
                  colorFilter: ColorFilter.mode(
                    Theme.of(context).extension<ExtraColors>()!.decorAccent,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          right: 0,
          top: -21,
          child: SvgPicture.asset(
            'assets/banners/star_sharp.svg',
            colorFilter: ColorFilter.mode(
              colorScheme.tertiaryContainer,
              BlendMode.srcIn,
            ),
          ),
        ),
        Scaffold(
          backgroundColor: Colors.transparent,
          body: Column(
            children: [
              Expanded(
                child: ListView(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    const SizedBox(height: 56),
                    Center(
                      child: _buildLogo(context, isDemoGuest: isDemoGuest),
                    ),
                    const SizedBox(height: 88),
                    Center(
                      child: TitleMediumEmphasized(
                        text: "Schön, dass du da bist!",
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      isDemoGuest
                          ? kDemoProfileText
                          : "Du hast noch keinen Account? Dann hol dir deinen Zugang zu CLÄP",
                      style: descriptionStyle,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: FilledButton(
                        onPressed: isDemoGuest
                            ? null
                            : () => context.router.root.push(RegisterRoute()),
                        child: const Text('Registrieren'),
                      ),
                    ),
                    if (!isDemoGuest) ...[
                      const SizedBox(height: 24),
                      Center(
                        child: TitleSmall(text: "Du hast schon einen Account?"),
                      ),
                      Center(
                        child: TextButton(
                          onPressed: () =>
                              context.router.root.push(LoginRoute()),
                          child: const Text('Einloggen'),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: isDemoGuest
                    ? FilledButton(
                        onPressed: selectTenant,
                        child: const Text('Andere Gemeinde auswählen'),
                      )
                    : OutlinedButton(
                        onPressed: selectTenant,
                        child: const Text('Andere Gemeinde auswählen'),
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
