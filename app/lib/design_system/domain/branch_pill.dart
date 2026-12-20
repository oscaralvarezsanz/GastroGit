import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../brand_assets.dart';
import '../theme/theme_context_ext.dart';
import '../tokens/gastro_contrast.dart';
import 'formatters/branch_label_formatter.dart';
import 'models/branch_view.dart';

/// GastroGit branch pill widget displaying lane color, branch glyph, and monospace name (ADR-012, ADR-017 §8).
class BranchPill extends StatelessWidget {
  const BranchPill({
    super.key,
    required this.branch,
    this.selected = false,
    this.showVariantPrefix = false,
    this.compactGitOnly = false,
    this.onTap,
  });

  final BranchView branch;
  final bool selected;
  final bool showVariantPrefix;
  final bool compactGitOnly;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lanes = context.tokens.lanes;
    final normalizedIndex =
        (branch.laneIndex % lanes.length + lanes.length) % lanes.length;
    final laneColor = lanes[normalizedIndex];

    final unselectedBg = Color.alphaBlend(
      laneColor.withValues(alpha: 0.12),
      context.colors.surface,
    );
    final backgroundColor = selected ? laneColor : unselectedBg;

    // Resolve accessible high-contrast foreground color
    final Color fgColor;
    if (selected) {
      fgColor = accessibleForegroundFor(laneColor);
    } else {
      final laneRatio = contrastRatio(laneColor, unselectedBg);
      fgColor = laneRatio >= 4.5 ? laneColor : context.colors.onSurface;
    }

    final content = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(context.tokens.radius.pill),
        border: Border.all(color: laneColor, width: 2.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showVariantPrefix && !compactGitOnly) ...[
            Flexible(
              child: Text(
                l10n.variantSelectorPrefix(
                  BranchLabelFormatter.displayName(
                    branch.name,
                    l10n,
                    isDefault: branch.isDefault,
                  ),
                ),
                style: context.text.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: fgColor,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: selected
                    ? fgColor.withValues(alpha: 0.2)
                    : laneColor.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(context.tokens.radius.sm),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    BrandAssets.iconBranch,
                    width: 12,
                    height: 12,
                    excludeFromSemantics: true,
                    colorFilter: ColorFilter.mode(fgColor, BlendMode.srcIn),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    branch.name,
                    style: context.tokens.mono.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: fgColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ] else ...[
            SvgPicture.asset(
              BrandAssets.iconBranch,
              width: 14,
              height: 14,
              excludeFromSemantics: true,
              colorFilter: ColorFilter.mode(fgColor, BlendMode.srcIn),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                branch.name,
                style: context.tokens.mono.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: fgColor,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (!compactGitOnly && branch.isDefault) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: selected
                      ? fgColor.withValues(alpha: 0.2)
                      : laneColor.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(
                    context.tokens.radius.pill,
                  ),
                ),
                child: Text(
                  l10n.labelDefault,
                  style: TextStyle(
                    fontFamily: context.tokens.mono.fontFamily,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: fgColor,
                  ),
                ),
              ),
            ],
          ],
          if (onTap != null) ...[
            const SizedBox(width: 4),
            Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: fgColor),
          ],
        ],
      ),
    );

    final interactiveChild = ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      child: Center(widthFactor: 1.0, heightFactor: 1.0, child: content),
    );

    return Semantics(
      button: onTap != null,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: onTap != null
            ? InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(context.tokens.radius.pill),
                child: interactiveChild,
              )
            : content,
      ),
    );
  }
}
