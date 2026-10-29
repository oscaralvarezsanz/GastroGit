import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  group('ARB Parity & Coverage Test', () {
    late Map<String, dynamic> enJson;
    late Map<String, dynamic> esJson;
    late Set<String> enKeys;
    late Set<String> esKeys;

    setUpAll(() {
      final enFile = File(p.join('lib', 'core', 'l10n', 'arb', 'app_en.arb'));
      final esFile = File(p.join('lib', 'core', 'l10n', 'arb', 'app_es.arb'));

      expect(enFile.existsSync(), isTrue, reason: 'app_en.arb must exist');
      expect(esFile.existsSync(), isTrue, reason: 'app_es.arb must exist');

      enJson = jsonDecode(enFile.readAsStringSync()) as Map<String, dynamic>;
      esJson = jsonDecode(esFile.readAsStringSync()) as Map<String, dynamic>;

      enKeys = enJson.keys.where((k) => !k.startsWith('@')).toSet();
      esKeys = esJson.keys.where((k) => !k.startsWith('@')).toSet();
    });

    test('app_en.arb and app_es.arb have identical key sets', () {
      final missingInEs = enKeys.difference(esKeys);
      final missingInEn = esKeys.difference(enKeys);

      expect(
        missingInEs,
        isEmpty,
        reason: 'Keys present in en but missing in es: $missingInEs',
      );
      expect(
        missingInEn,
        isEmpty,
        reason: 'Keys present in es but missing in en: $missingInEn',
      );
    });

    test('required key groups from spec §4.3 are all present', () {
      const requiredKeys = [
        // app*
        'appName',
        'appTagline',
        // nav*
        'navExplore',
        'navMyRecipes',
        'navProfile',
        // action*
        'actionRetry',
        'actionCancel',
        'actionContinue',
        'actionSave',
        'actionDelete',
        'actionCopy',
        'actionCopied',
        'actionSignIn',
        'actionSignUp',
        'actionSignOut',
        'actionBrowseAsGuest',
        // error*
        'errorValidation',
        'errorUnauthenticated',
        'errorTokenCompromised',
        'errorForbidden',
        'errorNotFound',
        'errorNonFastForward',
        'errorConflict',
        'errorRateLimited',
        'errorNetwork',
        'errorGeneric',
        // empty* / offline*
        'emptyMyRecipes',
        'emptySearch',
        'offlineBanner',
        // quantity* / unit*
        'unitG',
        'unitKg',
        'unitMg',
        'unitMl',
        'unitCl',
        'unitDl',
        'unitL',
        'unitTsp',
        'unitTbsp',
        'unitCup',
        'unitTimes',
        'unitPiece',
        'unitClove',
        'unitSlice',
        'unitPinch',
        'unitToTaste',
      ];

      for (final key in requiredKeys) {
        expect(
          enKeys,
          contains(key),
          reason: 'app_en.arb missing required key $key',
        );
        expect(
          esKeys,
          contains(key),
          reason: 'app_es.arb missing required key $key',
        );
      }
    });

    Set<String> extractPlaceholders(
      dynamic value,
      Map<String, dynamic> json,
      String key,
    ) {
      final placeholders = <String>{};
      final meta = json['@$key'];
      if (meta is Map<String, dynamic> &&
          meta['placeholders'] is Map<String, dynamic>) {
        placeholders.addAll(
          (meta['placeholders'] as Map<String, dynamic>).keys,
        );
      } else if (value is String) {
        final matches = RegExp(r'\{([a-zA-Z0-9_]+)[,\}]').allMatches(value);
        for (final m in matches) {
          placeholders.add(m.group(1)!);
        }
      }
      return placeholders;
    }

    test('placeholders match identically between en and es for every key', () {
      for (final key in enKeys) {
        final enPlaceholders = extractPlaceholders(enJson[key], enJson, key);
        final esPlaceholders = extractPlaceholders(esJson[key], esJson, key);

        expect(
          esPlaceholders,
          equals(enPlaceholders),
          reason:
              'Placeholder mismatch for key "$key": en has $enPlaceholders, es has $esPlaceholders',
        );
      }
    });
  });
}
