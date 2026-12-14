import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/auth/controllers/auth_provider.dart';
import 'package:claep/features/profile/widgets/delete_profile_sheet.dart';
import 'package:claep/shared/models/app_exception.dart';

import '../../../helpers/fake_auth_notifier.dart';

class _DeletingAuthNotifier extends FakeAuthNotifier {
  _DeletingAuthNotifier(super.sessionManager, super.ref, {this.error});

  final AppException? error;
  final passwords = <String>[];

  @override
  Future<void> deleteProfile(String password) async {
    passwords.add(password);
    if (error != null) throw error!;
  }
}

Future<_DeletingAuthNotifier> _pump(
  WidgetTester tester, {
  AppException? error,
  VoidCallback? onDeleted,
}) async {
  await tester.pumpWidget(ProviderScope(
    overrides: [
      authProvider.overrideWith(
        (ref) => _DeletingAuthNotifier(
          ref.read(sessionManagerProvider),
          ref,
          error: error,
        ),
      ),
    ],
    child: MaterialApp(
      home: Scaffold(body: DeleteProfileSheet(onDeleted: onDeleted ?? () {})),
    ),
  ));
  return ProviderScope.containerOf(
    tester.element(find.byType(DeleteProfileSheet)),
  ).read(authProvider.notifier) as _DeletingAuthNotifier;
}

Finder get _deleteButton => find.widgetWithText(FilledButton, 'Profil löschen');

bool _enabled(WidgetTester tester) =>
    tester.widget<FilledButton>(_deleteButton).onPressed != null;

void main() {
  testWidgets('Löschen erst mit Passwort', (tester) async {
    await _pump(tester);
    expect(_enabled(tester), isFalse);

    await tester.enterText(find.byType(TextField), 'Geheim123!');
    await tester.pump();
    expect(_enabled(tester), isTrue);
  });

  testWidgets('löscht mit dem Passwort und meldet Erfolg', (tester) async {
    var deleted = false;
    final notifier = await _pump(tester, onDeleted: () => deleted = true);

    await tester.enterText(find.byType(TextField), 'Geheim123!');
    await tester.pump();
    await tester.tap(_deleteButton);
    // The spinner keeps running: in the app, onDeleted closes the sheet.
    await tester.pump();

    expect(notifier.passwords, ['Geheim123!']);
    expect(deleted, isTrue);
  });

  testWidgets('falsches Passwort: Fehler am Feld, Dialog bleibt',
      (tester) async {
    var deleted = false;
    await _pump(
      tester,
      error: AppException('Das Passwort stimmt nicht.'),
      onDeleted: () => deleted = true,
    );

    await tester.enterText(find.byType(TextField), 'falsch');
    await tester.pump();
    await tester.tap(_deleteButton);
    await tester.pumpAndSettle();

    expect(find.text('Das Passwort stimmt nicht.'), findsOneWidget);
    expect(deleted, isFalse);
    expect(_enabled(tester), isTrue);
  });

  testWidgets('Passwortfeld ist für VoiceOver beschriftet', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester);

    expect(
      tester.getSemantics(find.byType(EditableText)),
      isSemantics(isTextField: true, isObscured: true),
    );
    expect(
      find.bySemanticsLabel(RegExp('^Passwort')),
      findsOneWidget,
    );
    semantics.dispose();
  });
}
