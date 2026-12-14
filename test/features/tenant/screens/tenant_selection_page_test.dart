import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/content/controllers/help_provider.dart';
import 'package:claep/features/tenant/controllers/tenant_provider.dart';
import 'package:claep/features/tenant/controllers/tenant_theme_provider.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/features/tenant/screens/tenant_selection_page.dart';
import 'package:claep/shared/models/app_exception.dart';
import 'package:claep/shared/theme/tenant_palette.dart';
import 'package:claep/shared/theme/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fake_router.dart';
import '../../../helpers/test_tenant.dart';

const _demo = TenantConfig(
  slug: 'deine-gemeinde',
  name: 'Deine Gemeinde',
  cmsUrl: 'http://demo',
  apiToken: 'd',
  theme: TenantTheme.claep,
  features: {},
  isDemo: true,
);

TenantConfig _tenant(String name) => TenantConfig(
      slug: name.toLowerCase(),
      name: name,
      cmsUrl: 'http://cms.test',
      apiToken: 't',
      theme: TenantTheme.claep,
      features: const {},
    );

/// [legal] stands in for the legal texts tenant, which would otherwise need
/// the tenant storage.
///
/// [current] is the chosen Gemeinde; with one the page is in switch mode.
Widget _app(
  List<Override> overrides, {
  TenantConfig? legal,
  TenantConfig? current,
  FakeRouter? router,
}) =>
    ProviderScope(
      overrides: [
        legalTextsTenantProvider.overrideWithValue(legal),
        currentTenantProvider.overrideWithBuild((ref, notifier) => current),
        tenantThemeProvider.overrideWithValue(
          TenantThemes(
            light: buildTheme(TenantPalette.claep, Brightness.light),
            dark: buildTheme(TenantPalette.claep, Brightness.dark),
          ),
        ),
        ...overrides,
      ],
      child: MaterialApp(
        home: withFakeRouter(
          router ?? FakeRouter(),
          const TenantSelectionPage(),
        ),
      ),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('zeigt Kopfbereich, Demo-Modus und Buchstaben', (tester) async {
    await tester.pumpWidget(_app([
      tenantListProvider.overrideWith((ref) async => [testTenant, _demo]),
    ]));
    await tester.pumpAndSettle();

    expect(find.text('Deine Jugendapp'), findsOneWidget);
    expect(find.text('Wähle deine Gemeinde'), findsOneWidget);
    expect(find.text('Demo-Modus'), findsOneWidget);
    expect(find.text('Demo – Beispieldaten'), findsNothing);
    expect(find.text('T'), findsOneWidget);
    expect(find.text('Testdorf'), findsOneWidget);
  });

  testWidgets('Einträge sind Buttons, Buchstaben Überschriften', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_app([
      tenantListProvider.overrideWith((ref) async => [testTenant, _demo]),
    ]));
    await tester.pumpAndSettle();

    expect(
      tester.getSemantics(find.text('Demo-Modus')),
      isSemantics(
        label: 'Demo-Modus, Demo mit Beispieldaten',
        isButton: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(find.text('Testdorf')),
      isSemantics(label: 'Testdorf', isButton: true, hasTapAction: true),
    );
    expect(
      tester.getSemantics(find.text('T')),
      isSemantics(label: 'T', isHeader: true),
    );
    semantics.dispose();
  });

  testWidgets('Suche zeigt nur Treffer am Namensanfang', (tester) async {
    await tester.pumpWidget(_app([
      tenantListProvider.overrideWith(
        (ref) async => [testTenant, _demo, _tenant('Eutin')],
      ),
    ]));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('tenantSearchField')), 'Eu');
    await tester.pumpAndSettle();

    expect(find.text('Eutin'), findsOneWidget);
    expect(find.text('Testdorf'), findsNothing);
    expect(find.text('Demo-Modus'), findsNothing);
    expect(find.text('E'), findsNothing);
  });

  testWidgets('Suche ohne Treffer zeigt „Kein Ergebnis“', (tester) async {
    await tester.pumpWidget(_app([
      tenantListProvider.overrideWith((ref) async => [testTenant]),
    ]));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('tenantSearchField')),
      'Tostedt',
    );
    await tester.pumpAndSettle();

    expect(find.text('Kein Ergebnis'), findsOneWidget);
  });

  testWidgets('„Gemeinde nicht dabei?“ steht unter der Liste und bei keinem Treffer',
      (tester) async {
    await tester.pumpWidget(_app([
      tenantListProvider.overrideWith((ref) async => [testTenant]),
    ]));
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(OutlinedButton, 'Gemeinde nicht dabei?'),
      findsOneWidget,
    );

    await tester.enterText(find.byKey(const Key('tenantSearchField')), 'Xy');
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(OutlinedButton, 'Gemeinde nicht dabei?'),
      findsOneWidget,
    );
  });

  testWidgets('Rechtslinks nur, wenn es Texte dafür gibt', (tester) async {
    // Tall enough that the links at the end of the lazy list get built.
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app([
      tenantListProvider.overrideWith((ref) async => [testTenant, _demo]),
    ], legal: _demo));
    await tester.pumpAndSettle();
    expect(find.text('Impressum'), findsOneWidget);
    expect(find.text('Datenschutz'), findsOneWidget);

    await tester.pumpWidget(_app([
      tenantListProvider.overrideWith((ref) async => [testTenant]),
    ]));
    await tester.pumpAndSettle();
    expect(find.text('Impressum'), findsNothing);
  });

  testWidgets('Suche sagt die Trefferzahl an', (tester) async {
    await tester.pumpWidget(_app([
      tenantListProvider.overrideWith(
        (ref) async => [testTenant, _tenant('Eutin'), _tenant('Eulertal')],
      ),
    ]));
    await tester.pumpAndSettle();
    tester.takeAnnouncements();

    await tester.enterText(find.byKey(const Key('tenantSearchField')), 'Eu');
    await tester.pump();
    expect(
      tester.takeAnnouncements(),
      [isAccessibilityAnnouncement('2 Gemeinden')],
    );

    await tester.enterText(find.byKey(const Key('tenantSearchField')), 'Xy');
    await tester.pump();
    expect(
      tester.takeAnnouncements(),
      [isAccessibilityAnnouncement('Kein Ergebnis')],
    );

    await tester.enterText(find.byKey(const Key('tenantSearchField')), '');
    await tester.pump();
    expect(tester.takeAnnouncements(), isEmpty);
  });

  testWidgets('ohne gewählte Gemeinde gibt es kein Zurück', (tester) async {
    await tester.pumpWidget(_app([
      tenantListProvider.overrideWith((ref) async => [testTenant]),
    ]));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Zurück'), findsNothing);
  });

  group('Gemeinde wechseln', () {
    testWidgets('Zurück schließt die Auswahl', (tester) async {
      final router = FakeRouter();
      await tester.pumpWidget(_app([
        tenantListProvider.overrideWith((ref) async => [testTenant]),
      ], current: testTenant, router: router));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Zurück'));
      expect(router.pops, 1);
    });

    testWidgets('die aktuelle Gemeinde schließt die Auswahl ohne Rückfrage',
        (tester) async {
      final router = FakeRouter();
      await tester.pumpWidget(_app([
        tenantListProvider.overrideWith((ref) async => [testTenant]),
      ], current: testTenant, router: router));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Testdorf'));
      await tester.pumpAndSettle();

      expect(router.pops, 1);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('fragt erst bei einer anderen Gemeinde nach', (tester) async {
      await tester.pumpWidget(_app([
        tenantListProvider.overrideWith(
          (ref) async => [testTenant, _tenant('Eutin')],
        ),
      ], current: testTenant));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Eutin'));
      await tester.pumpAndSettle();

      expect(find.text('Zu „Eutin“ wechseln?'), findsOneWidget);
    });
  });

  group('kleines Gerät (iPhone SE)', () {
    void useSmallScreen(WidgetTester tester) {
      tester.view.physicalSize = const Size(375, 667);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    testWidgets('mit Tastatur bleibt Platz für die Liste', (tester) async {
      useSmallScreen(tester);
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      await tester.pumpWidget(_app([
        tenantListProvider.overrideWith((ref) async => [testTenant, _demo]),
      ]));
      await tester.pumpAndSettle();

      expect(find.text('Deine Jugendapp'), findsNothing);
      expect(find.text('Testdorf').hitTestable(), findsOneWidget);
    });

    testWidgets('doppelte Schriftgröße läuft nicht über', (tester) async {
      useSmallScreen(tester);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(_app([
        tenantListProvider.overrideWith((ref) async => [testTenant, _demo]),
      ]));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Wähle deine Gemeinde').hitTestable(), findsOneWidget);
      expect(
        find.textContaining('Mit CLÄP weißt du immer Bescheid'),
        findsOneWidget,
      );
    });
  });

  testWidgets('Fehler zeigt „Nochmal probieren“', (tester) async {
    await tester.pumpWidget(_app([
      tenantListProvider.overrideWith(
        (ref) async => throw AppException('Keine Verbindung.'),
      ),
    ]));
    await tester.pumpAndSettle();

    expect(find.text('Keine Verbindung.'), findsOneWidget);
    expect(find.text('Nochmal probieren'), findsOneWidget);
  });

  testWidgets('zeigt den Hinweis nach automatischem Verlassen', (tester) async {
    await tester.pumpWidget(_app([
      tenantListProvider.overrideWith((ref) async => [testTenant]),
      tenantNoticeProvider.overrideWithValue('„Wolkenheim“ ist nicht mehr verfügbar.'),
    ]));
    await tester.pumpAndSettle();

    expect(find.text('„Wolkenheim“ ist nicht mehr verfügbar.'), findsOneWidget);
  });
}
