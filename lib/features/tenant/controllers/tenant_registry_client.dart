import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/shared/models/app_exception.dart';
import 'package:claep/shared/services/error_handler.dart';

const _loadErrorMessage = 'Gemeinden konnten nicht geladen werden.';

/// Result of loading the registry. [skippedSlugs] names entries that were
/// left out because they are invalid — they still exist in the CMS, so a
/// skipped tenant must not count as removed.
typedef TenantRegistry = ({
  List<TenantConfig> tenants,
  Set<String> skippedSlugs,
});

/// Loads the list of Gemeinden from the central CMS (plugin
/// `tenant-registry`). The endpoint is public, so no token is sent.
class TenantRegistryClient {
  TenantRegistryClient(
    this._httpClient,
    this._registryUrl, {
    this.requireHttps = kReleaseMode,
  });

  final http.Client _httpClient;
  final String _registryUrl;

  /// Only https for the registry and the tenant CMS URLs, see
  /// [TenantConfig.fromJson].
  final bool requireHttps;

  Future<List<TenantConfig>> fetchTenants() async =>
      (await fetchRegistry()).tenants;

  Future<TenantRegistry> fetchRegistry() async {
    final uri = _registryUri();

    final http.Response response;
    try {
      response = await _httpClient
          .get(uri)
          .timeout(const Duration(seconds: 15));
    } catch (e) {
      throw AppException(ErrorHandler.parseError(e));
    }

    if (response.statusCode != 200) {
      debugPrint(
        '[Tenant] registry error (${response.statusCode}): ${response.body}',
      );
      throw AppException(
        ErrorHandler.parseContentLoadError(
          _loadErrorMessage,
          statusCode: response.statusCode,
        ),
      );
    }

    final List<dynamic> entries;
    try {
      entries = (json.decode(response.body) as Map<String, dynamic>)['data']
          as List<dynamic>;
    } catch (e) {
      throw AppException(_loadErrorMessage);
    }

    final tenants = <TenantConfig>[];
    final skippedSlugs = <String>{};
    for (final entry in entries) {
      try {
        tenants.add(
          TenantConfig.fromJson(
            entry as Map<String, dynamic>,
            requireHttps: requireHttps,
          ),
        );
      } catch (e) {
        debugPrint('[Tenant] skipping invalid registry entry: $e');
        if (entry is Map && entry['slug'] is String) {
          skippedSlugs.add(entry['slug'] as String);
        }
      }
    }
    return (tenants: tenants, skippedSlugs: skippedSlugs);
  }

  /// Fails before any request when the build has no usable registry URL, so
  /// a misconfigured release says so instead of calling into the void.
  Uri _registryUri() {
    final uri = buildRegistryUri(
      _registryUrl,
      '/api/tenants',
      requireHttps: requireHttps,
    );
    if (uri == null) throw AppException(_loadErrorMessage);
    return uri;
  }
}

/// `<registryUrl><path>`, or null when the build has no usable registry URL
/// (missing, no host, or http where only https is allowed).
Uri? buildRegistryUri(
  String registryUrl,
  String path, {
  required bool requireHttps,
}) {
  final base = Uri.tryParse(registryUrl);
  final isValid = base != null &&
      base.host.isNotEmpty &&
      (base.scheme == 'https' || (!requireHttps && base.scheme == 'http'));
  if (!isValid) {
    debugPrint(
      '[Tenant] TENANT_REGISTRY_URL is missing or not allowed: '
      '"$registryUrl"',
    );
    return null;
  }
  return Uri.parse('$registryUrl$path');
}

/// Order for the selection screen: by name, demo tenants last.
List<TenantConfig> sortTenantsForSelection(Iterable<TenantConfig> tenants) {
  return tenants.toList()
    ..sort((a, b) {
      if (a.isDemo != b.isDemo) return a.isDemo ? 1 : -1;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
}
