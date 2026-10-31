import 'package:flutter/material.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../theme/theme_context_ext.dart';

/// GastroGit badge indicating whether a recipe repository is public or private (ADR-017 §8).
class VisibilityBadge extends StatelessWidget {
  const VisibilityBadge({super.key, required this.isPublic});

  final bool isPublic;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final backgroundColor = isPublic
        ? context.colors.secondaryContainer
        : context.colors.surfaceContainer;
    final foregroundColor = isPublic
        ? context.colors.onSecondaryContainer
        : context.colors.onSurfaceVariant;
    final label = isPublic ? l10n.visibilityPublic : l10n.visibilityPrivate;
    final iconData = isPublic ? Icons.public_rounded : Icons.lock_rounded;

    return Semantics(
      label: label,
      container: true,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(context.tokens.radius.sm),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(iconData, size: 14, color: foregroundColor),
            const SizedBox(width: 4),
            Text(
              label,
              style: context.text.labelSmall?.copyWith(
                color: foregroundColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
