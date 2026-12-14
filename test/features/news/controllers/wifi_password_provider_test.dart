import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/auth/controllers/auth_provider.dart';
import 'package:claep/features/auth/models/auth_state.dart';
import 'package:claep/features/news/controllers/wifi_password_controller.dart';
import 'package:claep/features/news/controllers/wifi_password_provider.dart';
import 'package:claep/features/news/models/wifi_password_model.dart';

import '../../../helpers/fake_auth_notifier.dart';

class _CountingWifiController implements WifiPasswordController {
  int calls = 0;

  @override
  Future<WifiPassword> fetchWifiPassword() async {
    calls++;
    return WifiPassword(password: 'pw$calls', expiresAt: DateTime(2030));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('lädt nach dem Login neu', () async {
    // After the hidden login in the demo, a guest-time error must not stick.
    final controller = _CountingWifiController();
    final container = ProviderContainer(
      overrides: [
        wifiPasswordControllerProvider.overrideWithValue(controller),
        authProvider.overrideWith(
          (ref) => FakeAuthNotifier(ref.read(sessionManagerProvider), ref),
        ),
      ],
    );
    addTearDown(container.dispose);
    final sub = container.listen(wifiPasswordProvider, (_, _) {});
    addTearDown(sub.close);

    expect((await container.read(wifiPasswordProvider.future)).password, 'pw1');

    container.read(authProvider.notifier).state = const AuthState(jwt: 'jwt');

    expect((await container.read(wifiPasswordProvider.future)).password, 'pw2');
    expect(controller.calls, 2);
  });
}
