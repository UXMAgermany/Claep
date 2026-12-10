import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:claep/shared/services/connectivity_service.dart';

final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  final service = ConnectivityService();
  ref.onDispose(() => service.dispose());
  return service;
});

final connectivityStatusProvider = StreamProvider<bool>((ref) {
  final connectivityService = ref.watch(connectivityServiceProvider);
  return connectivityService.onConnectivityChanged;
});

final hasInternetProvider = FutureProvider<bool>((ref) async {
  final connectivityService = ref.watch(connectivityServiceProvider);
  return await connectivityService.checkConnectivity();
});

// Set when a manual refresh fails so the banner shows even if the OS still
// reports a connection (captive portal / server down).
final refreshFailedProvider = StateProvider<bool>((ref) => false);

/// Runs a pull-to-refresh [task] and toggles [refreshFailedProvider] so the
/// offline banner appears when the refresh fails while a list is already shown.
/// The list itself stays put — the notifiers rethrow only to signal the banner.
Future<void> runRefresh(WidgetRef ref, Future<void> Function() task) async {
  try {
    await task();
    ref.read(refreshFailedProvider.notifier).state = false;
  } catch (_) {
    ref.read(refreshFailedProvider.notifier).state = true;
  }
}
