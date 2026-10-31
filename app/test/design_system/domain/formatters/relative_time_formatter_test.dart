import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/design_system/domain/formatters/relative_time_formatter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

void main() {
  group('RelativeTimeFormatter', () {
    late AppLocalizations l10nEn;
    late AppLocalizations l10nEs;
    final fixedNow = DateTime.utc(2026, 10, 30, 12, 0, 0);

    setUpAll(() async {
      await initializeDateFormatting('en');
      await initializeDateFormatting('es');
      l10nEn = await AppLocalizations.delegate.load(const Locale('en'));
      l10nEs = await AppLocalizations.delegate.load(const Locale('es'));
    });

    test('formats time less than 1 minute as just now', () {
      final time = fixedNow.subtract(const Duration(seconds: 35));

      expect(
        RelativeTimeFormatter.format(
          time,
          l10nEn,
          const Locale('en'),
          clock: () => fixedNow,
        ),
        equals('just now'),
      );
      expect(
        RelativeTimeFormatter.format(
          time,
          l10nEs,
          const Locale('es'),
          clock: () => fixedNow,
        ),
        equals('ahora mismo'),
      );
    });

    test('formats minutes correctly', () {
      final time = fixedNow.subtract(const Duration(minutes: 5));

      expect(
        RelativeTimeFormatter.format(
          time,
          l10nEn,
          const Locale('en'),
          clock: () => fixedNow,
        ),
        equals('5 min ago'),
      );
      expect(
        RelativeTimeFormatter.format(
          time,
          l10nEs,
          const Locale('es'),
          clock: () => fixedNow,
        ),
        equals('hace 5 min'),
      );
    });

    test('formats hours correctly', () {
      final time = fixedNow.subtract(const Duration(hours: 2));

      expect(
        RelativeTimeFormatter.format(
          time,
          l10nEn,
          const Locale('en'),
          clock: () => fixedNow,
        ),
        equals('2 h ago'),
      );
      expect(
        RelativeTimeFormatter.format(
          time,
          l10nEs,
          const Locale('es'),
          clock: () => fixedNow,
        ),
        equals('hace 2 h'),
      );
    });

    test('formats yesterday correctly', () {
      final time = fixedNow.subtract(const Duration(hours: 26));

      expect(
        RelativeTimeFormatter.format(
          time,
          l10nEn,
          const Locale('en'),
          clock: () => fixedNow,
        ),
        equals('yesterday'),
      );
      expect(
        RelativeTimeFormatter.format(
          time,
          l10nEs,
          const Locale('es'),
          clock: () => fixedNow,
        ),
        equals('ayer'),
      );
    });

    test('formats date beyond 7 days as localized short date', () {
      final time = fixedNow.subtract(const Duration(days: 14));
      final expectedEn = DateFormat.MMMd('en').format(time);
      final expectedEs = DateFormat.MMMd('es').format(time);

      expect(
        RelativeTimeFormatter.format(
          time,
          l10nEn,
          const Locale('en'),
          clock: () => fixedNow,
        ),
        equals(expectedEn),
      );
      expect(
        RelativeTimeFormatter.format(
          time,
          l10nEs,
          const Locale('es'),
          clock: () => fixedNow,
        ),
        equals(expectedEs),
      );
    });
  });
}
