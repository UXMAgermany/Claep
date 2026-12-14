import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:claep/features/tenant/controllers/tenant_request_client.dart';
import 'package:claep/features/tenant/models/tenant_requests.dart';
import 'package:claep/features/tenant/screens/tenant_suggestion_page.dart';
import 'package:claep/shared/models/app_exception.dart';

class _FakeClient extends TenantRequestClient {
  _FakeClient({this.error}) : super(http.Client(), 'http://unused');

  final AppException? error;
  final sent = <TenantSuggestion>[];

  @override
  Future<void> submitSuggestion(TenantSuggestion suggestion) async {
    if (error != null) throw error!;
    sent.add(suggestion);
  }
}

/// Opens the page from a start screen, so closing it can be observed.
Widget _app(_FakeClient client) => ProviderScope(
      overrides: [tenantRequestClientProvider.overrideWithValue(client)],
      child: MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const TenantSuggestionPage(),
              ),
            ),
            child: const Text('start'),
          ),
        ),
      ),
    );

Future<void> _open(WidgetTester tester, _FakeClient client) async {
  await tester.pumpWidget(_app(client));
  await tester.tap(find.text('start'));
  await tester.pumpAndSettle();
}

Finder get _submit => find.widgetWithText(FilledButton, 'Vorschlag absenden');
Finder _field(String label) => find.widgetWithText(TextField, label);

bool _enabled(WidgetTester tester) =>
    tester.widget<FilledButton>(_submit).onPressed != null;

void main() {
  testWidgets('Senden erst mit Gemeinde, Leerzeichen zählen nicht',
      (tester) async {
    await _open(tester, _FakeClient());
    expect(_enabled(tester), isFalse);

    await tester.enterText(_field('Gemeinde/Stadt (Pflichtfeld)'), '   ');
    await tester.pump();
    expect(_enabled(tester), isFalse);

    await tester.enterText(_field('Gemeinde/Stadt (Pflichtfeld)'), 'Eutin');
    await tester.pump();
    expect(_enabled(tester), isTrue);
  });

  testWidgets('sendet die Eingaben und zeigt den Erfolg', (tester) async {
    final client = _FakeClient();
    await _open(tester, client);

    await tester.enterText(_field('Gemeinde/Stadt (Pflichtfeld)'), ' Eutin ');
    await tester.enterText(
      _field('Bundesland oder Region (optional)'),
      'Schleswig-Holstein',
    );
    await tester.pump();
    await tester.tap(_submit);
    await tester.pumpAndSettle();

    expect(client.sent.single.name, ' Eutin ');
    expect(client.sent.single.region, 'Schleswig-Holstein');
    expect(find.text('Dein Vorschlag wurde gesendet.'), findsOneWidget);
    expect(
      tester.takeAnnouncements(),
      contains(isAccessibilityAnnouncement('Dein Vorschlag wurde gesendet.')),
    );

    await tester.tap(find.text('Schließen'));
    await tester.pumpAndSettle();
    expect(find.text('start'), findsOneWidget);
  });

  testWidgets('Fehler zeigt Snackbar und behält die Eingaben', (tester) async {
    await _open(tester, _FakeClient(error: AppException('Offline.')));

    await tester.enterText(_field('Gemeinde/Stadt (Pflichtfeld)'), 'Eutin');
    await tester.pump();
    await tester.tap(_submit);
    await tester.pumpAndSettle();

    expect(find.text('Offline.'), findsOneWidget);
    expect(find.text('Eutin'), findsOneWidget);
    expect(_enabled(tester), isTrue);
  });

  testWidgets('X ohne Eingabe schließt direkt', (tester) async {
    await _open(tester, _FakeClient());

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    expect(find.text('start'), findsOneWidget);
  });

  testWidgets('X mit Eingabe fragt nach', (tester) async {
    await _open(tester, _FakeClient());
    await tester.enterText(_field('Gemeinde/Stadt (Pflichtfeld)'), 'Eutin');

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('Nachricht verwerfen?'), findsOneWidget);

    await tester.tap(find.text('Verwerfen'));
    await tester.pumpAndSettle();
    expect(find.text('start'), findsOneWidget);
  });
}
