import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/auth/screens/auth_page.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';
import 'package:claep/shared/theme/tenant_palette.dart';
import 'package:claep/shared/theme/theme.dart';

Widget _page({required bool isDemoGuest}) => ProviderScope(
      overrides: [demoGuestProvider.overrideWithValue(isDemoGuest)],
      child: MaterialApp(
        theme: buildTheme(TenantPalette.claep, Brightness.light),
        home: const AuthPage(),
      ),
    );

void main() {
  testWidgets('ausgeloggt: Registrieren und Einloggen', (tester) async {
    await tester.pumpWidget(_page(isDemoGuest: false));
    expect(find.text('Registrieren'), findsOneWidget);
    expect(find.text('Einloggen'), findsOneWidget);
    expect(find.text(kDemoProfileText), findsNothing);
    expect(
      find.widgetWithText(OutlinedButton, 'Andere Gemeinde auswählen'),
      findsOneWidget,
    );
  });

  testWidgets('Demo-Gast: Demo-Hinweis, Registrieren gesperrt, kein Login',
      (tester) async {
    await tester.pumpWidget(_page(isDemoGuest: true));
    expect(find.text('Schön, dass du da bist!'), findsOneWidget);
    expect(find.text(kDemoProfileText), findsOneWidget);
    final register = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Registrieren'),
    );
    expect(register.onPressed, isNull);
    expect(find.text('Einloggen'), findsNothing);
    expect(find.text('Du hast schon einen Account?'), findsNothing);
    expect(
      find.widgetWithText(FilledButton, 'Andere Gemeinde auswählen'),
      findsOneWidget,
    );
  });

  testWidgets('Demo-Gast: Logo ist für VoiceOver eine Taste ohne Hinweis',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_page(isDemoGuest: true));
    expect(
      tester.getSemantics(find.bySemanticsLabel('CLÄP')),
      isSemantics(label: 'CLÄP', isButton: true, hasTapAction: true),
    );
    semantics.dispose();
  });
}
