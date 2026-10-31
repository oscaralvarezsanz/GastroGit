import 'package:flutter/material.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../theme/theme_context_ext.dart';
import 'branch_pill.dart';
import 'commit_hash.dart';
import 'formatters/relative_time_formatter.dart';
import 'models/branch_view.dart';
import 'models/commit_view.dart';

/// Row building block for commit history and graphs (ADR-011, ADR-017 §8).
class CommitNode extends StatelessWidget {
  const CommitNode({
    super.key,
    required this.commit,
    required this.laneColor,
    this.isHead = false,
    this.branches = const [],
    this.showTopLine = false,
    this.showBottomLine = false,
    this.onTap,
  });

  final CommitView commit;
  final Color laneColor;
  final bool isHead;
  final List<BranchView> branches;
  final bool showTopLine;
  final bool showBottomLine;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final relativeTime = RelativeTimeFormatter.format(
      commit.createdAt,
      l10n,
      locale,
    );

    final authorText = commit.authorHandle != null
        ? '@${commit.authorHandle}'
        : commit.authorName;

    final dotWidget = _buildDot(context);

    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Left column with connector lines and 16px dot
            SizedBox(
              width: 24,
              child: Column(
                children: [
                  Container(
                    width: 2,
                    height: 8,
                    color: showTopLine ? laneColor : Colors.transparent,
                  ),
                  dotWidget,
                  Expanded(
                    child: Container(
                      width: 2,
                      color: showBottomLine ? laneColor : Colors.transparent,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Right column: message, meta row, branch pills
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    commit.message,
                    style: context.text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: context.colors.onSurface,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      CommitHash(hash: commit.hash),
                      if (authorText != null) ...[
                        Text(
                          '·',
                          style: TextStyle(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          authorText,
                          style: context.text.bodyMedium?.copyWith(
                            color: context.colors.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                      Text(
                        '·',
                        style: TextStyle(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        relativeTime,
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  if (branches.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: branches
                          .map((b) => BranchPill(branch: b))
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return Semantics(
      button: onTap != null,
      container: true,
      child: Material(
        color: Colors.transparent,
        child: onTap != null
            ? InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(context.tokens.radius.sm),
                child: content,
              )
            : content,
      ),
    );
  }

  Widget _buildDot(BuildContext context) {
    if (isHead) {
      // Ring + filled centre
      return Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: context.colors.surface,
          border: Border.all(color: laneColor, width: 2),
        ),
        child: Center(
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: laneColor,
            ),
          ),
        ),
      );
    }

    if (commit.isMerge) {
      // Double ring
      return Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: context.colors.surface,
          border: Border.all(color: laneColor, width: 2),
        ),
        child: Center(
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: laneColor, width: 1.5),
            ),
          ),
        ),
      );
    }

    // Normal dot
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: laneColor,
      ),
    );
  }
}
