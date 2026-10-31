import 'package:flutter/material.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../theme/theme_context_ext.dart';
import 'formatters/quantity_formatter.dart';
import 'models/quantity_view.dart';

/// Visual emphasis level for [QuantityChip] (ADR-017 §8).
enum QuantityEmphasis { normal, strong }

/// GastroGit chip displaying formatted recipe quantities (ADR-006, ADR-017 §8).
class QuantityChip extends StatelessWidget {
  const QuantityChip({
    super.key,
    required this.quantity,
    this.emphasis = QuantityEmphasis.normal,
  });

  final QuantityView quantity;
  final QuantityEmphasis emphasis;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final text = QuantityFormatter.format(quantity, l10n, locale);
    final isTaste = quantity.unitCode.toLowerCase().trim() == 'to_taste';

    final isStrong = emphasis == QuantityEmphasis.strong;
    final backgroundColor = isStrong
        ? context.colors.primaryContainer
        : context.colors.surfaceContainer;
    final textColor = isStrong
        ? context.colors.onPrimaryContainer
        : (isTaste
              ? context.colors.onSurfaceVariant
              : context.colors.onSurface);

    final textStyle = context.tokens.tabular.copyWith(
      color: textColor,
      fontSize: 13,
      fontWeight: isStrong ? FontWeight.w600 : FontWeight.w500,
      fontStyle: isTaste ? FontStyle.italic : FontStyle.normal,
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 56),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(context.tokens.radius.sm),
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: textStyle,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
