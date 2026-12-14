import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:claep/features/tenant/controllers/tenant_request_client.dart';
import 'package:claep/features/tenant/models/tenant_requests.dart';
import 'package:claep/features/tenant/screens/contact_request_page.dart';

class _FakeClient extends TenantRequestClient {
  _FakeClient() : super(http.Client(), 'http://unused');

  final sent = <ContactRequest>[];

  @override
  Future<void> submitContactRequest(ContactRequest request) async {
    sent.add(request);
  }
}

Widget _app(_FakeClient client) => ProviderScope(
  overrides: [tenantRequestClientProvider.overrideWithValue(client)],
  child: const MaterialApp(home: ContactRequestPage()),
);

/// Tall view, so the whole form is built in the lazy list.
Future<void> _pump(WidgetTester tester, _FakeClient client) async {
  tester.view.physicalSize = const Size(800, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_app(client));
}

Finder get _submit => find.widgetWithText(FilledButton, 'Nachricht senden');
Finder _field(String label) => find.widgetWithText(TextField, label);

bool _enabled(WidgetTester tester) =>
    tester.widget<FilledButton>(_submit).onPressed != null;

Future<void> _fillRequired(
  WidgetTester tester, {
  String email = 'kim@example.org',
}) async {
  await tester.enterText(
    _field('Vor- und Nachname (Pflichtfeld)'),
    'Kim Muster',
  );
  await tester.enterText(_field('E-Mail-Adresse (Pflichtfeld)'), email);
  await tester.enterText(_field('Gemeinde/Stadt (Pflichtfeld)'), 'Eutin');
  await tester.pump();
}

void main() {
  testWidgets('Senden erst mit Name, gültiger E-Mail und Gemeinde', (
    tester,
  ) async {
    await _pump(tester, _FakeClient());
    expect(_enabled(tester), isFalse);

    await _fillRequired(tester, email: 'kim@');
    expect(_enabled(tester), isFalse);

    await tester.enterText(
      _field('E-Mail-Adresse (Pflichtfeld)'),
      'kim@example.org',
    );
    await tester.pump();
    expect(_enabled(tester), isTrue);
  });

  testWidgets('E-Mail-Fehler erst nach Verlassen des Feldes', (tester) async {
    await _pump(tester, _FakeClient());
    const error = 'Bitte gib eine gültige E-Mail-Adresse ein.';

    await tester.enterText(_field('E-Mail-Adresse (Pflichtfeld)'), 'kim@');
    await tester.pump();
    expect(find.text(error), findsNothing);

    await tester.tap(_field('Gemeinde/Stadt (Pflichtfeld)'));
    await tester.pump();
    expect(find.text(error), findsOneWidget);
  });

  testWidgets('Bereich: einer wählbar, nochmal tippen hebt auf', (
    tester,
  ) async {
    final client = _FakeClient();
    await _pump(tester, client);
    await _fillRequired(tester);

    await tester.tap(find.text('Politik'));
    await tester.pump();
    await tester.tap(find.text('Verwaltung'));
    await tester.pump();
    expect(
      tester
          .widget<FilterChip>(find.widgetWithText(FilterChip, 'Politik'))
          .selected,
      isFalse,
    );
    await tester.tap(find.text('Verwaltung'));
    await tester.pump();

    await tester.ensureVisible(_submit);
    await tester.tap(_submit);
    await tester.pumpAndSettle();

    expect(client.sent.single.area, isNull);
    expect(client.sent.single.email, 'kim@example.org');
    expect(find.text('Deine Nachricht wurde gesendet.'), findsOneWidget);
  });

  testWidgets('gewählter Bereich wird gesendet und als ausgewählt gemeldet', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final client = _FakeClient();
    await _pump(tester, client);
    await _fillRequired(tester);

    await tester.tap(find.text('Schule/Bildung'));
    await tester.pump();
    expect(
      tester.getSemantics(find.widgetWithText(FilterChip, 'Schule/Bildung')),
      isSemantics(isSelected: true),
    );

    await tester.ensureVisible(_submit);
    await tester.tap(_submit);
    await tester.pumpAndSettle();
    expect(client.sent.single.area, ContactArea.schuleBildung);
    semantics.dispose();
  });

  testWidgets('zeigt den Datenschutz-Hinweis mit Link', (tester) async {
    await _pump(tester, _FakeClient());

    expect(
      find.textContaining('Mit dem Absenden stimmst du zu'),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(TextButton, 'Mehr dazu in der Datenschutzerklärung'),
      findsOneWidget,
    );
  });
}
