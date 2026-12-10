import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:claep/features/tenant/controllers/tenant_request_client.dart';
import 'package:claep/features/tenant/models/tenant_requests.dart';
import 'package:claep/shared/models/app_exception.dart';
import 'package:claep/shared/services/error_handler.dart';

TenantRequestClient _client(
  Future<http.Response> Function(http.Request) handler,
) =>
    TenantRequestClient(MockClient(handler), 'http://localhost:1339');

void main() {
  group('Modelle', () {
    test('Vorschlag lässt leere optionale Felder weg und trimmt', () {
      expect(
        const TenantSuggestion(name: ' Eutin ', region: '  ').toJson(),
        {'name': 'Eutin'},
      );
    });

    test('Kontakt schickt den CMS-Wert des Bereichs', () {
      expect(
        const ContactRequest(
          name: 'Kim',
          email: 'kim@example.org',
          municipality: 'Eutin',
          area: ContactArea.schuleBildung,
          message: 'Hallo',
        ).toJson(),
        {
          'name': 'Kim',
          'email': 'kim@example.org',
          'municipality': 'Eutin',
          'area': 'schule-bildung',
          'message': 'Hallo',
        },
      );
    });

    test('Bereiche mit Label und CMS-Wert wie im CMS', () {
      expect(
        [for (final a in ContactArea.values) '${a.label}=${a.cmsKey}'],
        [
          'Verwaltung=verwaltung',
          'Jugendpflege=jugendpflege',
          'Politik=politik',
          'Schule/Bildung=schule-bildung',
          'Soziales=soziales',
          'Sonstiges=sonstiges',
        ],
      );
    });
  });

  group('TenantRequestClient', () {
    test('Vorschlag geht als data an /api/tenant-suggestions', () async {
      late http.Request captured;
      await _client((request) async {
        captured = request;
        return http.Response('{"data":{"ok":true}}', 201);
      }).submitSuggestion(const TenantSuggestion(name: 'Eutin'));

      expect(captured.method, 'POST');
      expect(
        captured.url.toString(),
        'http://localhost:1339/api/tenant-suggestions',
      );
      expect(jsonDecode(captured.body), {
        'data': {'name': 'Eutin'},
      });
      expect(captured.headers.containsKey('Authorization'), isFalse);
    });

    test('Kontakt geht an /api/contact-requests', () async {
      late http.Request captured;
      await _client((request) async {
        captured = request;
        return http.Response('{"data":{"ok":true}}', 201);
      }).submitContactRequest(
        const ContactRequest(
          name: 'Kim',
          email: 'kim@example.org',
          municipality: 'Eutin',
        ),
      );

      expect(
        captured.url.toString(),
        'http://localhost:1339/api/contact-requests',
      );
    });

    test('429 meldet „zu viele Anfragen“', () async {
      final client = _client((_) async => http.Response('{}', 429));

      await expectLater(
        client.submitSuggestion(const TenantSuggestion(name: 'Eutin')),
        throwsA(
          isA<AppException>().having(
            (e) => e.message,
            'message',
            ErrorHandler.parseError(null, statusCode: 429),
          ),
        ),
      );
    });

    test('anderer Fehlerstatus meldet „Senden hat nicht geklappt“', () async {
      final client = _client((_) async => http.Response('{}', 400));

      await expectLater(
        client.submitSuggestion(const TenantSuggestion(name: 'Eutin')),
        throwsA(
          isA<AppException>().having(
            (e) => e.message,
            'message',
            "Senden hat nicht geklappt. Versuch's nochmal.",
          ),
        ),
      );
    });

    test('keine Verbindung meldet den Verbindungstext', () async {
      final client = _client(
        (_) async => throw const SocketException('offline'),
      );

      await expectLater(
        client.submitSuggestion(const TenantSuggestion(name: 'Eutin')),
        throwsA(
          isA<AppException>().having(
            (e) => e.message,
            'message',
            ErrorHandler.parseError(const SocketException('offline')),
          ),
        ),
      );
    });

    test('ungültige Registry-Adresse sendet nichts', () async {
      var called = false;
      final client = TenantRequestClient(
        MockClient((_) async {
          called = true;
          return http.Response('{}', 201);
        }),
        '',
      );

      await expectLater(
        client.submitSuggestion(const TenantSuggestion(name: 'Eutin')),
        throwsA(isA<AppException>()),
      );
      expect(called, isFalse);
    });
  });
}
