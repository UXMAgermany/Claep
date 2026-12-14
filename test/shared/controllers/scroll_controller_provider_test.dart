import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/shared/controllers/scroll_controller_provider.dart';

void main() {
  late ProviderContainer container;
  late ScrollControllerNotifier notifier;

  setUp(() {
    container = ProviderContainer();
    addTearDown(container.dispose);
    notifier = container.read(scrollControllerProvider.notifier);
  });

  test('registers and resolves a controller by tab index', () {
    final controller = ScrollController();
    addTearDown(controller.dispose);

    notifier.registerController(0, controller);

    expect(notifier.getController(0), same(controller));
  });

  test('unregister removes the controller when it is still ours', () {
    final controller = ScrollController();
    addTearDown(controller.dispose);

    notifier.registerController(0, controller);
    notifier.unregisterController(0, controller);

    expect(notifier.getController(0), isNull);
  });

  test('unregister does not clobber a newer page that took over the index', () {
    // Simulates the logged-out -> overview transition: both pages are briefly
    // mounted under the same tab index. The incoming page registers its own
    // controller before the disposing page unregisters.
    final oldController = ScrollController();
    final newController = ScrollController();
    addTearDown(oldController.dispose);
    addTearDown(newController.dispose);

    notifier.registerController(0, oldController);
    notifier.registerController(0, newController); // incoming page takes over
    notifier.unregisterController(0, oldController); // disposing page cleans up

    expect(notifier.getController(0), same(newController));
  });
}
