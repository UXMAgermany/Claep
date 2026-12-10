import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/features/auth/controllers/auth_provider.dart';
import 'package:claep/router/controllers/app_router.gr.dart';
import 'package:claep/shared/widgets/login_required_dialog.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';
import 'package:claep/shared/widgets/demo_locked.dart';

/// Message shown when a logged-out user hits a gated achievements action.
const String kAchievementsLoginMessage =
    'Melde dich an und entdecke alle unsere Inhalte!';

/// Opens the QR scanner when authenticated. The demo guest gets the demo
/// notice, everyone else the login prompt. Shared by the drawer FAB and the
/// achievements screen headers.
void openScannerOrLogin(BuildContext context, WidgetRef ref) {
  if (ref.read(authProvider).isAuthenticated) {
    context.router.push(const QrScannerRoute());
  } else if (ref.read(demoGuestProvider)) {
    showDemoNotice(context);
  } else {
    LoginRequiredDialog.show(context, message: kAchievementsLoginMessage);
  }
}
