import 'package:flutter/material.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/design_system/components/containers/gg_card.dart';
import 'package:gastrogit/design_system/domain/chef_chip.dart';
import 'package:gastrogit/design_system/domain/formatters/relative_time_formatter.dart';
import 'package:gastrogit/design_system/domain/gastro_network_image.dart';
import 'package:gastrogit/design_system/domain/recipe_address.dart';
import 'package:gastrogit/design_system/domain/visibility_badge.dart';
import 'package:gastrogit/design_system/theme/theme_context_ext.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';

/// Reusable on-brand card displaying a recipe summary (ADR-017 §7, ADR-019 §1).
class RecipeCard extends StatelessWidget {
  const RecipeCard({
    required this.recipe,
    this.showVisibility = false,
    this.onTap,
    this.onOwnerTap,
    super.key,
  });

  /// The recipe summary to display.
  final RecipeSummary recipe;

  /// Whether to display the [VisibilityBadge] (e.g. in My Recipes).
  final bool showVisibility;

  /// Callback when the card is tapped.
  final VoidCallback? onTap;

  /// Callback when the recipe owner is tapped.
  final VoidCallback? onOwnerTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l10n = context.l10n;
    final hasDescription =
        recipe.description != null && recipe.description!.trim().isNotEmpty;
    final coverPhoto = recipe.coverPhoto;

    final visibilityLabel = showVisibility
        ? (recipe.isPublic ? l10n.visibilityPublic : l10n.visibilityPrivate)
        : '';
    final semanticsLabel = StringBuffer(recipe.name)
      ..write(', by ${recipe.ownerHandle}');
    if (showVisibility) {
      semanticsLabel.write(', $visibilityLabel');
    }
    if (hasDescription) {
      semanticsLabel.write('. ${recipe.description!.trim()}');
    }

    final bodyContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Top row: Culinary Dish Title + optional VisibilityBadge
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                recipe.name,
                style: theme.textTheme.headlineSmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (showVisibility) ...[
              const SizedBox(width: GastroSpacing.smValue),
              VisibilityBadge(isPublic: recipe.isPublic),
            ],
          ],
        ),
        const SizedBox(height: GastroSpacing.xsValue),

        // Monospace address below title
        RecipeAddress(
          ownerHandle: recipe.ownerHandle,
          slug: recipe.slug,
          onOwnerTap: onOwnerTap,
        ),

        // Optional description
        if (hasDescription) ...[
          const SizedBox(height: GastroSpacing.xsValue),
          Text(
            recipe.description!.trim(),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: cs.onSurfaceVariant,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],

        const SizedBox(height: GastroSpacing.mdValue),

        // Footer: ChefChip + Relative time (Wrap ensures 200% text scale never overflows)
        Wrap(
          spacing: GastroSpacing.mdValue,
          runSpacing: GastroSpacing.xsValue,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ChefChip(
              handle: recipe.ownerHandle,
              avatar: recipe.ownerAvatar,
              onTap: onOwnerTap,
            ),
            Text(
              RelativeTimeFormatter.format(
                recipe.createdAt,
                l10n,
                Localizations.localeOf(context),
              ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );

    return Semantics(
      label: semanticsLabel.toString(),
      button: true,
      child: GgCard(
        onTap: onTap,
        padding: coverPhoto != null ? EdgeInsets.zero : null,
        child: coverPhoto == null
            ? bodyContent
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(
                        (context.tokens.radius.md - 1).clamp(
                          0.0,
                          double.infinity,
                        ),
                      ),
                    ),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: GastroNetworkImage(
                        media: coverPhoto,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(context.tokens.spacing.lg),
                    child: bodyContent,
                  ),
                ],
              ),
      ),
    );
  }
}
