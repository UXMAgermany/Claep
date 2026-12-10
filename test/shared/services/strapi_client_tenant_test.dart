import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:claep/shared/models/app_exception.dart';

import '../../helpers/mock_strapi_client.dart';
import '../../helpers/test_tenant.dart';

void main() {
  test('GET geht an cmsUrl des Tenants mit dessen App-Token', () async {
    late http.Request captured;
    final client = createTestStrapiClient(
      MockClient((request) async {
        captured = request;
        return http.Response('{"data":[]}', 200);
      }),
    );

    await client.get('/api/news-posts', queryParams: {'sort': 'date'});

    expect(
      captured.url.toString(),
      '${testTenant.cmsUrl}/api/news-posts?sort=date',
    );
    expect(captured.headers['Authorization'], 'Bearer ${testTenant.apiToken}');
  });

  test('baseUrl ist cmsUrl des Tenants', () {
    final client = createTestStrapiClient(
      MockClient((_) async => http.Response('', 200)),
    );

    expect(client.baseUrl, testTenant.cmsUrl);
  });

  test('ohne Tenant wirft jede Anfrage eine AppException', () async {
    var requested = false;
    final client = createTestStrapiClient(
      MockClient((_) async {
        requested = true;
        return http.Response('', 200);
      }),
      tenant: null,
    );

    await expectLater(
      client.get('/api/news-posts'),
      throwsA(isA<AppException>()),
    );
    expect(requested, isFalse);
  });
}
