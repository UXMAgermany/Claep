import 'package:flutter/foundation.dart';

/// Areas a tenant can switch on or off. [cmsKey] matches the keys in the
/// `features` list of `GET /api/tenants`.
enum TenantFeature {
  news,
  events,
  surveys,
  shorts,
  groups,
  achievements;

  String get cmsKey => name;

  static TenantFeature? fromCmsKey(String key) {
    for (final feature in values) {
      if (feature.cmsKey == key) return feature;
    }
    return null;
  }
}

/// Colour scheme of a tenant. [cmsKey] matches the `theme` enumeration of the
/// CMS content type `tenant`.
enum TenantTheme {
  claep,
  pinkus;

  String get cmsKey => name;

  /// Unknown or missing values fall back to [claep], so an older app keeps
  /// working when the CMS gains a new theme.
  static TenantTheme fromCmsKey(String? key) {
    for (final theme in values) {
      if (theme.cmsKey == key) return theme;
    }
    return claep;
  }
}

/// One Gemeinde as delivered by the central tenant registry.
class TenantConfig {
  final String slug;
  final String name;
  final String cmsUrl;
  final String apiToken;
  final TenantTheme theme;
  final Set<TenantFeature> features;
  final bool isDemo;

  const TenantConfig({
    required this.slug,
    required this.name,
    required this.cmsUrl,
    required this.apiToken,
    required this.theme,
    required this.features,
    this.isDemo = false,
  });

  /// Throws a [FormatException] when a required field is missing or empty,
  /// or when `cmsUrl` is not an absolute http(s) URL. With [requireHttps]
  /// (the default in release builds) only https is accepted: `dart:io`
  /// ignores iOS ATS and the Android cleartext policy, so nothing else would
  /// stop the JWT from going out in plain text.
  factory TenantConfig.fromJson(
    Map<String, dynamic> json, {
    bool requireHttps = kReleaseMode,
  }) {
    final rawFeatures = json['features'];

    return TenantConfig(
      slug: _requireString(json, 'slug'),
      name: _requireString(json, 'name'),
      cmsUrl: _requireCmsUrl(json, requireHttps: requireHttps),
      apiToken: _requireString(json, 'apiToken'),
      theme: TenantTheme.fromCmsKey(json['theme'] as String?),
      features: rawFeatures is List
          ? rawFeatures
              .whereType<String>()
              .map(TenantFeature.fromCmsKey)
              .nonNulls
              .toSet()
          : const {},
      isDemo: json['isDemo'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'slug': slug,
        'name': name,
        'cmsUrl': cmsUrl,
        'apiToken': apiToken,
        'theme': theme.cmsKey,
        'features': features.map((feature) => feature.cmsKey).toList(),
        'isDemo': isDemo,
      };

  static String _requireString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('Tenant field "$key" is missing or empty.');
    }
    return value.trim();
  }

  /// The app appends `/api/...` to this URL, so it must be an absolute
  /// http(s) URL without query or fragment.
  static String _requireCmsUrl(
    Map<String, dynamic> json, {
    required bool requireHttps,
  }) {
    final url = _withoutTrailingSlash(_requireString(json, 'cmsUrl'));
    // Uri.tryParse silently percent-encodes whitespace, so reject it first.
    final uri = url.contains(RegExp(r'\s')) ? null : Uri.tryParse(url);
    final isValid = uri != null &&
        (uri.scheme == 'https' || (!requireHttps && uri.scheme == 'http')) &&
        uri.host.isNotEmpty &&
        !uri.hasQuery &&
        !uri.hasFragment;
    if (!isValid) {
      throw FormatException('Tenant field "cmsUrl" is not a valid URL: $url');
    }
    return url;
  }

  static String _withoutTrailingSlash(String url) {
    var result = url;
    while (result.endsWith('/')) {
      result = result.substring(0, result.length - 1);
    }
    return result;
  }
}
