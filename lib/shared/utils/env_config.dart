import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Centralized environment configuration with hybrid approach:
/// 1. First check --dart-define (compile-time, for production builds)
/// 2. Fall back to .env file (runtime, for local development)
/// 3. Finally fall back to hardcoded defaults
class EnvConfig {
  EnvConfig._();

  // Compile-time constants (from --dart-define)
  static const String _dartDefineMatomoUrl = String.fromEnvironment(
    'MATOMO_URL',
    defaultValue: '',
  );

  static const String _dartDefineMatomoSiteId = String.fromEnvironment(
    'MATOMO_SITE_ID',
    defaultValue: '',
  );

  static const String _dartDefineMatomoUserSalt = String.fromEnvironment(
    'MATOMO_USER_SALT',
    defaultValue: '',
  );

  static const String _dartDefineSupportEmail = String.fromEnvironment(
    'SUPPORT_EMAIL',
    defaultValue: '',
  );

  static const String _dartDefineUseFirebase = String.fromEnvironment(
    'USE_FIREBASE',
    defaultValue: '',
  );

  static const String _dartDefineTenantRegistryUrl = String.fromEnvironment(
    'TENANT_REGISTRY_URL',
    defaultValue: '',
  );

  /// Get value with fallback chain: --dart-define → .env → default
  static String _getEnvValue(
    String dartDefineValue,
    String envKey,
    String defaultValue,
  ) {
    if (dartDefineValue.isNotEmpty) {
      return dartDefineValue; // Production: use compile-time value
    }
    if (dotenv.isInitialized) {
      return dotenv.get(envKey, fallback: defaultValue); // Local dev: use .env
    }
    return defaultValue; // Tests or when .env doesn't exist
  }

  /// Same fallback chain as [_getEnvValue], for on/off flags.
  /// A value that is neither true/1 nor false/0 falls back to [defaultValue].
  static bool _getBoolEnvValue(
    String dartDefineValue,
    String envKey,
    bool defaultValue,
  ) {
    switch (_getEnvValue(dartDefineValue, envKey, '').trim().toLowerCase()) {
      case 'true':
      case '1':
        return true;
      case 'false':
      case '0':
        return false;
      default:
        return defaultValue;
    }
  }

  // Tenant Configuration

  /// Base URL of the central CMS that serves `GET /api/tenants`. The local
  /// default exists only outside release builds: a release without the value
  /// must fail visibly instead of calling localhost.
  static String get tenantRegistryUrl => _getEnvValue(
    _dartDefineTenantRegistryUrl,
    'TENANT_REGISTRY_URL',
    kReleaseMode ? '' : 'http://localhost:1339',
  );

  // Matomo Analytics Configuration
  static String get matomoUrl =>
      _getEnvValue(_dartDefineMatomoUrl, 'MATOMO_URL', '');

  static String get matomoSiteId =>
      _getEnvValue(_dartDefineMatomoSiteId, 'MATOMO_SITE_ID', '');

  static String get matomoUserSalt => _getEnvValue(
    _dartDefineMatomoUserSalt,
    'MATOMO_USER_SALT',
    'claep-matomo-default-salt-2026',
  );

  // Support Configuration
  static String get supportEmail => _getEnvValue(
    _dartDefineSupportEmail,
    'SUPPORT_EMAIL',
    'info-claep@uxma.com',
  );

  // Feature Flags

  /// Whether Firebase may be initialized and used. Firebase powers push
  /// notifications only, so turning this off disables push entirely.
  static bool get useFirebase =>
      _getBoolEnvValue(_dartDefineUseFirebase, 'USE_FIREBASE', true);

  // Helper to check if Matomo is configured
  static bool get isMatomoConfigured =>
      matomoUrl.isNotEmpty && matomoSiteId.isNotEmpty;
}
