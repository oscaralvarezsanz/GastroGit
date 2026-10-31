import '../../../core/l10n/gen/app_localizations.dart';

/// Formats cooking step duration seconds into human-readable strings (ADR-008).
abstract final class DurationFormatter {
  /// Formats [durationSeconds] using localized time units.
  static String format(int durationSeconds, AppLocalizations l10n) {
    if (durationSeconds < 60) {
      return '$durationSeconds ${l10n.unitSeconds}';
    }

    final sUnit = l10n.unitSeconds;
    final mUnit = l10n.unitMinutes;
    final hUnit = l10n.unitHours;

    if (durationSeconds < 3600) {
      final minutes = durationSeconds ~/ 60;
      final remainingSeconds = durationSeconds % 60;
      if (remainingSeconds == 0) {
        return '$minutes $mUnit';
      }
      return '$minutes $mUnit $remainingSeconds $sUnit';
    }

    final hours = durationSeconds ~/ 3600;
    final remainingMinutes = (durationSeconds % 3600) ~/ 60;
    final remainingSeconds = durationSeconds % 60;

    if (remainingMinutes == 0 && remainingSeconds == 0) {
      return '$hours $hUnit';
    }
    if (remainingSeconds == 0) {
      return '$hours $hUnit $remainingMinutes $mUnit';
    }
    if (remainingMinutes == 0) {
      return '$hours $hUnit $remainingSeconds $sUnit';
    }
    return '$hours $hUnit $remainingMinutes $mUnit $remainingSeconds $sUnit';
  }
}
