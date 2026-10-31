import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import '../../../core/l10n/gen/app_localizations.dart';

/// Formats timestamps into relative time indicators (ADR-011).
abstract final class RelativeTimeFormatter {
  /// Formats [dateTime] into a localized relative time string.
  ///
  /// [clock] can be injected for deterministic testing.
  static String format(
    DateTime dateTime,
    AppLocalizations l10n,
    Locale locale, {
    DateTime Function()? clock,
  }) {
    final now = clock?.call() ?? DateTime.now();
    final diff = now.difference(dateTime);

    if (diff.inSeconds < 60) {
      return l10n.relativeTimeJustNow;
    }

    if (diff.inMinutes < 60) {
      return l10n.relativeTimeMinutesAgo(diff.inMinutes);
    }

    final startOfToday = DateTime.utc(now.year, now.month, now.day);
    final startOfTarget = DateTime.utc(
      dateTime.year,
      dateTime.month,
      dateTime.day,
    );
    final daysDiff = startOfToday.difference(startOfTarget).inDays;

    if (diff.inHours < 24 && daysDiff == 0) {
      return l10n.relativeTimeHoursAgo(diff.inHours);
    }

    if (daysDiff == 1) {
      return l10n.relativeTimeYesterday;
    }

    return DateFormat.MMMd(locale.toString()).format(dateTime);
  }
}
