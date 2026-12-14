import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/features/auth/controllers/auth_provider.dart';
import 'package:claep/features/news/controllers/wifi_password_provider.dart';
import 'package:claep/features/profile/widgets/delete_profile_sheet.dart';
import 'package:claep/features/profile/widgets/demo_contact_card.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';
import 'package:claep/features/tenant/controllers/tenant_features_provider.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/router/controllers/app_router.gr.dart';
import 'package:claep/router/models/navigation_entry.dart';
import 'package:claep/router/screens/main_page.dart';
import 'package:claep/shared/extensions/padding_extension.dart';
import 'package:claep/shared/extensions/snackbar_extension.dart';
import 'package:claep/shared/utils/date_format_helper.dart';
import 'package:claep/shared/widgets/claep_bottom_sheet.dart';
import 'package:claep/shared/widgets/pattern_aware_scaffold.dart';
import 'package:claep/shared/widgets/settings_tile.dart';
import 'package:claep/shared/widgets/sub_page_app_bar.dart';
import 'package:claep/shared/widgets/text.dart';

@RoutePage()
class ProfileSettingsPage extends ConsumerWidget {
  const ProfileSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final isAuthenticated = authState.isAuthenticated;
    final isDemoGuest = ref.watch(demoGuestProvider);
    // The WLAN password belongs to news; only load it when it is shown.
    final showWifi = isAuthenticated &&
        ref.watch(tenantFeaturesProvider).isEnabled(TenantFeature.news);
    final wifiPasswordAsyncValue =
        showWifi ? ref.watch(wifiPasswordProvider) : null;
    void onLogout() {
      showClaepBottomSheet<void>(
        context: context,
        builder: (_) => const _LogoutBottomSheet(),
      );
    }

    return PatternAwareScaffold(
      appBar: SubPageAppBar(titleText: "Einstellungen"),
      body: ListView(
        children: [
          // WiFi Password Section (only logged in)
          if (wifiPasswordAsyncValue != null)
            wifiPasswordAsyncValue.when(
              data: (wifiPassword) {
                final formattedDate = DateFormatHelper.formatDate(
                  wifiPassword.expiresAt,
                );
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HeadlineSmallEmphasized(text: "WLAN-Passwort"),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceBright,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: TitleLargeEmphasized(
                                text: wifiPassword.password.toUpperCase(),
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            IconButton(
                              onPressed: () async {
                                await Clipboard.setData(
                                  ClipboardData(text: wifiPassword.password),
                                );
                                if (context.mounted) {
                                  WidgetsBinding.instance
                                      .addPostFrameCallback((_) {
                                    if (!context.mounted) return;
                                    context.showAppSnackbar("Jäp, kopiert.");
                                  });
                                }
                              },
                              icon: const Icon(Icons.copy),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      BodySmall(text: "gültig bis: $formattedDate"),
                    ],
                  ),
                ).withPaddingX(16);
              },
              loading: () => const SizedBox.shrink(),
              error: (error, stack) => const SizedBox.shrink(),
            ),
          const SizedBox(height: 16),
          Container(
            padding: EdgeInsets.only(top: 8, bottom: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerLowest,
            ),
            child: Column(
              children: [
                if (isAuthenticated) ...[
                  SettingsTile(
                    icon: Icons.person,
                    label: "Profilinformation",
                    description: "Avatar · Benutzername · Passwort",
                    onTap: () =>
                        context.router.push(const ProfileSettingsUserRoute()),
                  ),
                  SettingsTile(
                    icon: Icons.brush,
                    label: "Design",
                    description: "Farbmodus · Hintergrund",
                    onTap: () =>
                        context.router.push(const ProfileSettingsDesignRoute()),
                  ),
                  SettingsTile(
                    icon: Icons.notifications,
                    label: "Benachrichtigungen",
                    onTap: () => context.router
                        .push(const ProfileSettingsNotificationsRoute()),
                  ),
                ],
                SettingsTile(
                  icon: Icons.help_center,
                  label: "Hilfe und Support",
                  description: "Adressen · Problem melden",
                  onTap: () =>
                      context.router.push(const ProfileSettingsServiceRoute()),
                ),
                SettingsTile(
                  icon: Icons.info,
                  label: "Über CLÄP",
                  description:
                      "Impressum · Datenschutz · Nutzungsbedingungen · Verhaltenskodex",
                  onTap: () =>
                      context.router.push(const ProfileSettingsAboutRoute()),
                ),
                SettingsTile(
                  icon: Icons.location_city,
                  label: "Andere Gemeinde auswählen",
                  isLast: true,
                  onTap: () =>
                      context.router.root.push(const TenantSelectionRoute()),
                ),
              ],
            ),
          ),
          if (isDemoGuest) ...[
            const SizedBox(height: 16),
            const DemoContactCard().withPaddingX(16),
          ],
          if (isAuthenticated) ...[
            SizedBox(height: 16),
            Container(
              padding: EdgeInsets.only(top: 8, bottom: 8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerLowest,
              ),
              child: Column(
                children: [
                  SettingsTile(
                    icon: Icons.logout,
                    label: "Ausloggen",
                    description: authState.user?.email ?? "",
                    onTap: onLogout,
                  ),
                  SettingsTile(
                    icon: Icons.delete,
                    label: "Profil löschen",
                    iconColor: Theme.of(context).colorScheme.error,
                    textColor: Theme.of(context).colorScheme.error,
                    isLast: true,
                    onTap: () => _openDeleteProfile(context),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LogoutBottomSheet extends ConsumerStatefulWidget {
  const _LogoutBottomSheet();

  @override
  ConsumerState<_LogoutBottomSheet> createState() => _LogoutBottomSheetState();
}

class _LogoutBottomSheetState extends ConsumerState<_LogoutBottomSheet> {
  bool _isLoading = false;

  Future<void> _handleLogout() async {
    setState(() => _isLoading = true);

    final tabsRouter = context.tabsRouter;
    final homeIndex = tabIndexOf(NavigationElement.home);
    final profileStack = tabsRouter.stackRouterOfIndex(
      tabIndexOf(NavigationElement.profile),
    );

    try {
      await ref.read(authProvider.notifier).logout();
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }

    if (!mounted) return;

    Navigator.pop(context);
    ref.read(currentTabIndexProvider.notifier).state = homeIndex;
    tabsRouter.setActiveIndex(homeIndex);
    profileStack?.replaceAll([const AuthRoute()]);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Center(
            child: Icon(
              Icons.remove_rounded,
              size: 32,
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: TitleMedium(
                  text: "Möchtest du dich ausloggen?",
                ),
              ),
              SizedBox(width: 8),
              TextButton(
                onPressed: _isLoading ? null : () => Navigator.pop(context),
                child: LabelLarge(
                  text: 'Abbrechen',
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          FilledButton(
            onPressed: _isLoading ? null : _handleLogout,
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Ausloggen'),
          ),
        ],
      ),
    );
  }
}

/// Opens the delete confirmation. The routers and the provider container are
/// captured up front: once the account is gone the profile page is replaced
/// by the auth route.
void _openDeleteProfile(BuildContext context) {
  final container = ProviderScope.containerOf(context, listen: false);
  final tabsRouter = context.tabsRouter;
  final homeIndex = tabIndexOf(NavigationElement.home);
  final profileStack = tabsRouter.stackRouterOfIndex(
    tabIndexOf(NavigationElement.profile),
  );

  showClaepBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => DeleteProfileSheet(
      onDeleted: () {
        sheetContext.showAppSnackbar('Profil gelöscht.');
        Navigator.pop(sheetContext);
        container.read(currentTabIndexProvider.notifier).state = homeIndex;
        tabsRouter.setActiveIndex(homeIndex);
        profileStack?.replaceAll([const AuthRoute()]);
      },
    ),
  );
}
