import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:claep/shared/controllers/connectivity_provider.dart';
import 'package:claep/shared/widgets/offline_banner.dart';

class ConnectivityWrapper extends ConsumerWidget {
  final Widget child;

  const ConnectivityWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connectivityStatus = ref.watch(connectivityStatusProvider);

    // Clear the manual-refresh flag once the OS reports a connection again,
    // so the banner never sticks after connectivity returns.
    ref.listen(connectivityStatusProvider, (previous, next) {
      final backOnline = next.maybeWhen(
        data: (hasConnection) => hasConnection,
        orElse: () => false,
      );
      if (backOnline) {
        ref.read(refreshFailedProvider.notifier).state = false;
      }
    });

    final isOffline = connectivityStatus.maybeWhen(
      data: (hasConnection) => !hasConnection,
      orElse: () => false,
    );

    final showBanner = isOffline || ref.watch(refreshFailedProvider);

    return Column(
      children: [
        if (showBanner) const OfflineBanner(),
        Expanded(child: child),
      ],
    );
  }
}
