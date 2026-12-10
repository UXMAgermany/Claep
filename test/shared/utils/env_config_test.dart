import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:claep/shared/utils/env_config.dart';

void main() {
  tearDown(dotenv.clean);

  group('EnvConfig.useFirebase', () {
    test('ist an, wenn nichts konfiguriert ist', () {
      expect(EnvConfig.useFirebase, isTrue);
    });

    test('ist aus, wenn die .env USE_FIREBASE=false setzt', () {
      dotenv.loadFromString(envString: 'USE_FIREBASE=false');

      expect(EnvConfig.useFirebase, isFalse);
    });

    test('ist an, wenn die .env USE_FIREBASE=true setzt', () {
      dotenv.loadFromString(envString: 'USE_FIREBASE=true');

      expect(EnvConfig.useFirebase, isTrue);
    });

    test('ist aus bei USE_FIREBASE=0', () {
      dotenv.loadFromString(envString: 'USE_FIREBASE=0');

      expect(EnvConfig.useFirebase, isFalse);
    });

    test('faellt bei unlesbarem Wert auf den Default zurueck', () {
      dotenv.loadFromString(envString: 'USE_FIREBASE=nein');

      expect(EnvConfig.useFirebase, isTrue);
    });

    test('ist an, wenn die .env den Schluessel nicht enthaelt', () {
      dotenv.loadFromString(envString: 'TENANT_REGISTRY_URL=http://localhost:1339');

      expect(EnvConfig.useFirebase, isTrue);
    });
  });
}
