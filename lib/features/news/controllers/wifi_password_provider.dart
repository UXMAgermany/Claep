import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/features/auth/controllers/auth_provider.dart';
import 'package:claep/features/news/controllers/wifi_password_controller.dart';
import 'package:claep/features/news/models/wifi_password_model.dart';
import 'package:claep/main.dart';
import 'package:claep/shared/services/api_client.dart';

/// Provider for the WifiPasswordController
final wifiPasswordControllerProvider = Provider<WifiPasswordController>((ref) {
  final client = ref.watch(strapiClientProvider);
  final prefs = ref.watch(sharedPreferenceProviderGlobal);
  return WifiPasswordController(client, prefs);
});

/// Provider for fetching the WiFi password. The endpoint needs a user, so it
/// reloads on login and logout instead of keeping a logged-out error.
final wifiPasswordProvider = FutureProvider<WifiPassword>((ref) async {
  ref.watch(authProvider.select((auth) => auth.isAuthenticated));
  final controller = ref.watch(wifiPasswordControllerProvider);
  return await controller.fetchWifiPassword();
});
