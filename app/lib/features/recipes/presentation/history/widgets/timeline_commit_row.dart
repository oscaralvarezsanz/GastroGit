import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/design_system/brand_assets.dart';
import 'package:gastrogit/design_system/domain/branch_pill.dart';
import 'package:gastrogit/design_system/domain/commit_hash.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/design_system/theme/theme_context_ext.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';
import 'package:gastrogit/features/recipes/domain/graph/commit_graph_layout_models.dart';
import 'package:gastrogit/features/recipes/presentation/history/widgets/commit_graph_rail_painter.dart';

/// Single commit entry along the culinary history timeline (ADR-013, ADR-017 §3, ADR-019).
class TimelineCommitRow extends StatelessWidget {
  const TimelineCommitRow({
    super.key,
    required this.commit,
    required this.rowLayout,
    this.branchPills = const [],
    this.isSelected = false,
    this.isOwner = false,
    this.onTap,
    this.onBranchFromHere,
  });

  final CommitSummaryItem commit;
  final GraphRowLayout rowLayout;
  final List<BranchView> branchPills;
  final bool isSelected;
  final bool isOwner;
  final VoidCallback? onTap;
  final VoidCallback? onBranchFromHere;

  String _formatRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) {
      return 'just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 30) {
      return '${difference.inDays}d ago';
    } else {
      return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lanes = context.tokens.lanes;
    final timeStr = _formatRelativeTime(commit.createdAt);
    final railWidth = (rowLayout.maxActiveLanes.clamp(1, 10) * 18.0) + 16.0;

    final semanticsLabel = commit.isMerge
        ? l10n.timelineMergeCommitSemantics(
            commit.headline,
            commit.authorHandle ?? 'unknown',
            timeStr,
          )
        : l10n.timelineCommitSemantics(
            commit.headline,
            commit.authorHandle ?? 'unknown',
            timeStr,
          );

    return Semantics(
      label: semanticsLabel,
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected
            ? context.colors.surfaceContainerHighest
            : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Commit Graph Rail Canvas (wrapped in RepaintBoundary)
                SizedBox(
                  width: railWidth,
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: CommitGraphRailPainter(
                        rowLayout: rowLayout,
                        lanes: lanes,
                        nodeBackgroundColor: isSelected
                            ? context.colors.surfaceContainerHighest
                            : context.colors.surface,
                      ),
                    ),
                  ),
                ),

                // 2. Timeline Content Column
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: GastroSpacing.smValue,
                      horizontal: GastroSpacing.xsValue,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Headline ("What changed?")
                        Text(
                          commit.headline.isNotEmpty
                              ? commit.headline
                              : commit.message,
                          style: context.text.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),

                        // Tasting Note Preview ("Why: ...")
                        if (commit.tastingNote != null &&
                            commit.tastingNote!.trim().isNotEmpty) ...[
                          const SizedBox(height: GastroSpacing.xxsValue),
                          Row(
                            children: [
                              Icon(
                                Icons.eco_outlined,
                                size: 13,
                                color: context.colors.onSurfaceVariant,
                              ),
                              const SizedBox(width: GastroSpacing.xsValue),
                              Expanded(
                                child: Text(
                                  l10n.tastingNotePrefix(commit.tastingNote!),
                                  style: context.text.bodySmall?.copyWith(
                                    fontStyle: FontStyle.italic,
                                    color: context.colors.onSurfaceVariant,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],

                        const SizedBox(height: GastroSpacing.xsValue),

                        // Metadata row: Hash, Author, Relative time, Branch pills
                        Wrap(
                          spacing: GastroSpacing.xsValue,
                          runSpacing: GastroSpacing.xxsValue,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            CommitHash(hash: commit.hash),
                            if (commit.authorHandle != null)
                              Text(
                                '@${commit.authorHandle}',
                                style: context.text.labelSmall?.copyWith(
                                  color: context.colors.onSurfaceVariant,
                                ),
                              ),
                            Text(
                              timeStr,
                              style: context.text.labelSmall?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                            ...branchPills.map(
                              (b) => BranchPill(branch: b),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // 3. Trailing "Branch from here" CTA button for owner
                if (isOwner && onBranchFromHere != null)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(right: GastroSpacing.smValue),
                      child: IconButton(
                        key: const Key('timeline_row_branch_button'),
                        icon: SvgPicture.asset(
                          BrandAssets.iconBranch,
                          width: 16,
                          height: 16,
                          colorFilter: ColorFilter.mode(
                            context.colors.onSurfaceVariant,
                            BlendMode.srcIn,
                          ),
                        ),
                        tooltip: l10n.actionBranchFromHere,
                        onPressed: onBranchFromHere,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
