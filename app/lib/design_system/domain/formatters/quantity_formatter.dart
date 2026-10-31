import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:logging/logging.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../models/quantity_view.dart';

/// Formats ingredient quantities into presentation-ready localized strings (ADR-006).
abstract final class QuantityFormatter {
  static final _logger = Logger('QuantityFormatter');

  /// Formats [quantity] using [l10n] and [locale].
  static String format(
    QuantityView quantity,
    AppLocalizations l10n,
    Locale locale,
  ) {
    final code = quantity.unitCode.toLowerCase().trim();

    if (code == 'to_taste') {
      return l10n.unitToTaste;
    }

    final amountStr = formatAmount(quantity.amount, locale);

    // Multiplier unit (e.g. ×3)
    if (code == 'unit') {
      return '×$amountStr';
    }

    // Metric units
    final metricSymbol = _metricSymbol(code, l10n);
    if (metricSymbol != null) {
      return '$amountStr\u00A0$metricSymbol';
    }

    // Non-metric plural units
    final pluralPattern = _nonMetricPattern(code, quantity.amount ?? 1, l10n);
    if (pluralPattern != null) {
      final unitLabel = pluralPattern.replaceFirst(RegExp(r'^[^\s]+\s*'), '');
      return '$amountStr\u00A0$unitLabel';
    }

    // Unknown unit code
    _logger.warning('Unknown unit code: "${quantity.unitCode}"');
    return '$amountStr\u00A0${quantity.unitCode}';
  }

  /// Formats [amount] according to [locale], with at most 3 decimal places
  /// and trailing zeros stripped.
  static String formatAmount(double? amount, Locale locale) {
    if (amount == null) return '';
    final formatter = NumberFormat.decimalPattern(locale.toString())
      ..maximumFractionDigits = 3
      ..minimumFractionDigits = 0;
    return formatter.format(amount);
  }

  /// Formats [quantity] into spelled out string suitable for screen readers.
  /// E.g. "320 grams" / "320 gramos", "1 slice" / "2 slices".
  static String formatSpelledOut(
    QuantityView quantity,
    AppLocalizations l10n,
    Locale locale,
  ) {
    final code = quantity.unitCode.toLowerCase().trim();

    if (code == 'to_taste') {
      return l10n.unitToTaste;
    }

    final amount = quantity.amount;
    final num count = (amount != null && amount == amount.truncateToDouble())
        ? amount.toInt()
        : (amount ?? 1);

    final spelled = switch (code) {
      'g' => l10n.unitGramSpelled(count),
      'kg' => l10n.unitKilogramSpelled(count),
      'mg' => l10n.unitMilligramSpelled(count),
      'ml' => l10n.unitMilliliterSpelled(count),
      'cl' => l10n.unitCentiliterSpelled(count),
      'dl' => l10n.unitDeciliterSpelled(count),
      'l' => l10n.unitLiterSpelled(count),
      'tsp' => l10n.unitTeaspoonSpelled(count),
      'tbsp' => l10n.unitTablespoonSpelled(count),
      'cup' => l10n.unitCup(count),
      'pc' => l10n.unitPieceSpelled(count),
      'clove' => l10n.unitClove(count),
      'slice' => l10n.unitSlice(count),
      'pinch' => l10n.unitPinch(count),
      _ => null,
    };

    if (spelled != null) {
      return spelled;
    }

    return format(quantity, l10n, locale);
  }

  static String? _metricSymbol(String code, AppLocalizations l10n) {
    return switch (code) {
      'g' => l10n.unitG,
      'kg' => l10n.unitKg,
      'mg' => l10n.unitMg,
      'ml' => l10n.unitMl,
      'cl' => l10n.unitCl,
      'dl' => l10n.unitDl,
      'l' => l10n.unitL,
      _ => null,
    };
  }

  static String? _nonMetricPattern(
    String code,
    num count,
    AppLocalizations l10n,
  ) {
    return switch (code) {
      'tsp' => l10n.unitTsp(count),
      'tbsp' => l10n.unitTbsp(count),
      'cup' => l10n.unitCup(count),
      'pc' => l10n.unitPiece(count),
      'clove' => l10n.unitClove(count),
      'slice' => l10n.unitSlice(count),
      'pinch' => l10n.unitPinch(count),
      _ => null,
    };
  }
}
