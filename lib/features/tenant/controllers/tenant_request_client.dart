import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:claep/features/tenant/controllers/tenant_registry_client.dart';
import 'package:claep/features/tenant/models/tenant_requests.dart';
import 'package:claep/shared/models/app_exception.dart';
import 'package:claep/shared/services/error_handler.dart';
import 'package:claep/shared/utils/env_config.dart';

const _sendErrorMessage = "Senden hat nicht geklappt. Versuch's nochmal.";

/// Sends the forms of "Gemeinde nicht dabei?" to the central CMS (plugin
/// `tenant-registry`). Like the registry, the endpoints are public: there is
/// no Gemeinde and no login yet.
class TenantRequestClient {
  TenantRequestClient(
    this._httpClient,
    this._registryUrl, {
    this.requireHttps = kReleaseMode,
  });

  final http.Client _httpClient;
  final String _registryUrl;
  final bool requireHttps;

  Future<void> submitSuggestion(TenantSuggestion suggestion) =>
      _post('/api/tenant-suggestions', suggestion.toJson());

  Future<void> submitContactRequest(ContactRequest request) =>
      _post('/api/contact-requests', request.toJson());

  Future<void> _post(String path, Map<String, dynamic> data) async {
    final uri = buildRegistryUri(
      _registryUrl,
      path,
      requireHttps: requireHttps,
    );
    if (uri == null) throw AppException(_sendErrorMessage);

    final http.Response response;
    try {
      response = await _httpClient
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'data': data}),
          )
          .timeout(const Duration(seconds: 15));
    } catch (e) {
      throw AppException(ErrorHandler.parseError(e));
    }

    if (response.statusCode == 201) return;
    debugPrint('[Tenant] $path failed (${response.statusCode}): '
        '${response.body}');
    if (response.statusCode == 429) {
      throw AppException(ErrorHandler.parseError(null, statusCode: 429));
    }
    throw AppException(_sendErrorMessage);
  }
}

final tenantRequestClientProvider = Provider<TenantRequestClient>((ref) {
  return TenantRequestClient(http.Client(), EnvConfig.tenantRegistryUrl);
});
