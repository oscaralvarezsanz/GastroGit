import 'package:flutter/material.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../theme/theme_context_ext.dart';
import '../tokens/gastro_typography.dart';
import 'formatters/duration_formatter.dart';
import 'models/step_view.dart';
import 'models/temperature_view.dart';

/// GastroGit card widget displaying a cooking step with optional timer & temperature (ADR-008, ADR-017 §8).
class StepCard extends StatelessWidget {
  const StepCard({
    super.key,
    required this.step,
    this.selected = false,
    this.onTap,
  });

  final StepView step;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasDuration = step.durationSeconds != null;
    final hasTemperature = step.temperature != null;
    final showMeta = hasDuration || hasTemperature;

    final borderColor = selected
        ? context.colors.primary
        : context.colors.outlineVariant;
    final borderWidth = selected ? 2.0 : 1.0;
    final backgroundColor = selected
        ? Color.alphaBlend(
            context.colors.primary.withValues(alpha: 0.05),
            context.colors.surface,
          )
        : context.colors.surface;

    final stepNumberAnnouncement = l10n.semanticsStepNumber(step.number);
    final durationAnnouncement = hasDuration
        ? DurationFormatter.format(step.durationSeconds!, l10n)
        : null;
    final tempAnnouncement = hasTemperature
        ? _formatTemperature(step.temperature!)
        : null;
    final semanticsParts = <String>[
      stepNumberAnnouncement,
      step.instruction,
      ?durationAnnouncement,
      ?tempAnnouncement,
    ];
    final semanticsLabel = semanticsParts.join(', ');

    final content = Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(context.tokens.radius.md),
        border: Border.all(color: borderColor, width: borderWidth),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 32 px Fraunces numeral circle
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: context.colors.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Text(
              '${step.number}',
              style: TextStyle(
                fontFamily: GastroTypography.fontFamilyFraunces,
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: context.colors.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(width: 14),
          // Instruction and optional meta row
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.instruction,
                  style: context.text.bodyLarge?.copyWith(
                    color: context.colors.onSurface,
                  ),
                ),
                if (showMeta) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (hasDuration) ...[
                        Icon(
                          Icons.timer_rounded,
                          size: 16,
                          color: context.colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          DurationFormatter.format(step.durationSeconds!, l10n),
                          style: context.tokens.tabular.copyWith(
                            fontSize: 13,
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                      if (hasDuration && hasTemperature)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            '·',
                            style: TextStyle(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      if (hasTemperature) ...[
                        Icon(
                          Icons.thermostat_rounded,
                          size: 16,
                          color: context.colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _formatTemperature(step.temperature!),
                          style: context.tokens.tabular.copyWith(
                            fontSize: 13,
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    return Semantics(
      label: semanticsLabel,
      button: onTap != null,
      selected: selected,
      container: true,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: onTap != null
            ? InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(context.tokens.radius.md),
                child: content,
              )
            : content,
      ),
    );
  }

  String _formatTemperature(TemperatureView temp) {
    final unitStr = temp.unit == TemperatureUnitView.c ? '°C' : '°F';
    return '${temp.degrees} $unitStr';
  }
}
