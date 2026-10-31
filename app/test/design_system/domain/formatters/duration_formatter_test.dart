import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/design_system/domain/formatters/duration_formatter.dart';

void main() {
  group('DurationFormatter', () {
    late AppLocalizations l10nEn;
    late AppLocalizations l10nEs;

    setUpAll(() async {
      l10nEn = await AppLocalizations.delegate.load(const Locale('en'));
      l10nEs = await AppLocalizations.delegate.load(const Locale('es'));
    });

    test('formats durations correctly for en and es', () {
      expect(DurationFormatter.format(45, l10nEn), equals('45 s'));
      expect(DurationFormatter.format(45, l10nEs), equals('45 s'));

      expect(DurationFormatter.format(90, l10nEn), equals('1 min 30 s'));
      expect(DurationFormatter.format(90, l10nEs), equals('1 min 30 s'));

      expect(DurationFormatter.format(600, l10nEn), equals('10 min'));
      expect(DurationFormatter.format(600, l10nEs), equals('10 min'));

      expect(DurationFormatter.format(3600, l10nEn), equals('1 h'));
      expect(DurationFormatter.format(3600, l10nEs), equals('1 h'));

      expect(DurationFormatter.format(5400, l10nEn), equals('1 h 30 min'));
      expect(DurationFormatter.format(5400, l10nEs), equals('1 h 30 min'));
    });
  });
}
