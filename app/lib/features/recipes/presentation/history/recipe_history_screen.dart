import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/core/routing/app_routes.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/containers/gg_chip.dart';
import 'package:gastrogit/design_system/components/illustrations/gg_illustration.dart';
import 'package:gastrogit/design_system/components/navigation/gg_floating_top_bar.dart';
import 'package:gastrogit/design_system/components/states/gg_empty_state.dart';
import 'package:gastrogit/design_system/components/states/gg_error_state.dart';
import 'package:gastrogit/design_system/components/states/gg_loading_indicator.dart';
import 'package:gastrogit/design_system/domain/branch_pill.dart';
import 'package:gastrogit/design_system/domain/chef_chip.dart';
import 'package:gastrogit/design_system/domain/commit_hash.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/design_system/layout/two_pane_layout.dart';
import 'package:gastrogit/design_system/theme/theme_context_ext.dart';
import 'package:gastrogit/design_system/tokens/gastro_breakpoints.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';
import 'package:gastrogit/design_system/tokens/gastro_typography.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/auth/presentation/widgets/require_auth_sheet.dart';
import 'package:gastrogit/features/recipes/presentation/branches/create_variant_sheet.dart';
import 'package:gastrogit/features/recipes/presentation/branches/variant_switcher_sheet.dart';
import 'package:gastrogit/features/recipes/presentation/controllers/commit_detail_controller.dart';
import 'package:gastrogit/features/recipes/presentation/history/recipe_history_controller.dart';
import 'package:gastrogit/features/recipes/presentation/history/widgets/timeline_commit_row.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/culinary_visual_diff_card.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/tasting_note_callout.dart';

/// Interactive Recipe Timeline & Multi-Lane Commit Graph Screen (ADR-013, ADR-017, ADR-019).
class RecipeHistoryScreen extends ConsumerStatefulWidget {
  const RecipeHistoryScreen({
    super.key,
    required this.owner,
    required this.slug,
    this.branch,
  });

  final String owner;
  final String slug;
  final String? branch;

  @override
  ConsumerState<RecipeHistoryScreen> createState() =>
      _RecipeHistoryScreenState();
}

class _RecipeHistoryScreenState extends ConsumerState<RecipeHistoryScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.branch != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(
              recipeHistoryControllerProvider(
                widget.owner,
                widget.slug,
              ).notifier,
            )
            .filterByBranch(widget.branch);
      });
    }
  }

  void _openVariantSwitcher(
    BuildContext context,
    RecipeHistoryState state,
    bool isOwner,
  ) {
    final active = state.branches.firstWhere(
      (b) => b.name == (state.activeBranch ?? 'main'),
      orElse: () => state.branches.isNotEmpty
          ? state.branches.first
          : const BranchView(name: 'main', isDefault: true, laneIndex: 0),
    );

    showVariantSwitcher(
      context,
      owner: widget.owner,
      slug: widget.slug,
      activeBranch: active,
      isOwner: isOwner,
      currentCommitHash: active.headCommitId ?? state.selectedCommitHash ?? '',
      onBranchSelected: (branch) {
        ref
            .read(
              recipeHistoryControllerProvider(
                widget.owner,
                widget.slug,
              ).notifier,
            )
            .filterByBranch(branch.isDefault ? null : branch.name);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final stateAsync = ref.watch(
      recipeHistoryControllerProvider(widget.owner, widget.slug),
    );
    final controller = ref.read(
      recipeHistoryControllerProvider(widget.owner, widget.slug).notifier,
    );
    final authState = ref.watch(authControllerProvider);
    final isOwner = authState.currentUserHandle == widget.owner;
    final windowSize = WindowSize.of(context);
    final isExpanded = windowSize == WindowSize.expanded;

    return Scaffold(
      body: Column(
        children: [
          GgFloatingTopBar(
            onBack: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.recipe(widget.owner, widget.slug));
              }
            },
          ),
          Expanded(
            child: stateAsync.when(
              loading: () => const Center(child: GgLoadingIndicator()),
              error: (error, _) => Center(
                child: GgErrorState(
                  title: l10n.loadMoreError,
                  message: error.toString(),
                  onRetry: () => ref.refresh(
                    recipeHistoryControllerProvider(widget.owner, widget.slug),
                  ),
                ),
              ),
              data: (state) {
                if (state.commits.isEmpty) {
                  return Center(
                    child: GgEmptyState(
                      illustration: GgIllustrationType.emptyRecipes,
                      title: l10n.historyEmptyTitle,
                      message: l10n.historyEmptyMessage,
                    ),
                  );
                }

                // Top filter bar
                final filterBar = Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: GastroSpacing.mdValue,
                    vertical: GastroSpacing.smValue,
                  ),
                  decoration: BoxDecoration(
                    color: context.colors.surface,
                    border: Border(
                      bottom: BorderSide(
                        color: context.colors.outlineVariant.withValues(
                          alpha: 0.5,
                        ),
                      ),
                    ),
                  ),
                  child: Wrap(
                    spacing: GastroSpacing.smValue,
                    runSpacing: GastroSpacing.xsValue,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      // Variant switcher pill
                      if (state.activeBranch != null) ...[
                        BranchPill(
                          branch: state.branches.firstWhere(
                            (b) => b.name == state.activeBranch,
                            orElse: () => BranchView(name: state.activeBranch!),
                          ),
                          showVariantPrefix: true,
                          onTap: () =>
                              _openVariantSwitcher(context, state, isOwner),
                        ),
                      ] else ...[
                        GgChip(
                          label: l10n.filterAllVariants,
                          icon: const Icon(Icons.fork_right_rounded, size: 16),
                          selected: true,
                          onSelected: (_) =>
                              _openVariantSwitcher(context, state, isOwner),
                        ),
                      ],

                      // Main line only toggle chip
                      FilterChip(
                        label: Text(l10n.filterMainLineOnly),
                        selected: state.firstParentOnly,
                        onSelected: (_) => controller.toggleFirstParentOnly(),
                      ),
                    ],
                  ),
                );

                // Build timeline commit list
                final timelineList = NotificationListener<ScrollNotification>(
                  onNotification: (scrollInfo) {
                    if (scrollInfo.metrics.pixels >=
                        scrollInfo.metrics.maxScrollExtent - 200) {
                      controller.loadMore();
                    }
                    return false;
                  },
                  child: ListView.builder(
                    itemCount: state.commits.length,
                    itemBuilder: (context, index) {
                      final commit = state.commits[index];
                      final rowLayout = state.layouts[index];

                      // Associated branches matching this commit
                      final branchPills = state.branches.where((b) {
                        return b.headCommitId == commit.id ||
                            b.headCommitId == commit.hash;
                      }).toList();

                      return TimelineCommitRow(
                        commit: commit,
                        rowLayout: rowLayout,
                        branchPills: branchPills,
                        isSelected:
                            isExpanded &&
                            commit.hash == state.selectedCommitHash,
                        isOwner: isOwner,
                        onTap: () {
                          if (isExpanded) {
                            controller.selectCommit(commit.hash);
                          } else {
                            context.push(
                              AppRoutes.commit(
                                widget.owner,
                                widget.slug,
                                commit.hash,
                              ),
                            );
                          }
                        },
                        onBranchFromHere: () {
                          if (isOwner) {
                            showCreateVariantSheet(
                              context,
                              owner: widget.owner,
                              slug: widget.slug,
                              sourceCommitId: commit.id,
                            );
                          } else {
                            showRequireAuthSheet(
                              context,
                              returnUri:
                                  '/${widget.owner}/${widget.slug}/commits/${commit.hash}',
                            );
                          }
                        },
                      );
                    },
                  ),
                );

                if (!isExpanded) {
                  return Column(
                    children: [
                      filterBar,
                      Expanded(child: timelineList),
                    ],
                  );
                }

                // Expanded viewport: TwoPaneLayout master-detail inspection
                return Column(
                  children: [
                    filterBar,
                    Expanded(
                      child: TwoPaneLayout(
                        primaryWidth: 420.0,
                        primary: timelineList,
                        secondary: _CommitHistoryDetailPane(
                          owner: widget.owner,
                          slug: widget.slug,
                          commitHash: state.selectedCommitHash,
                          isOwner: isOwner,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Right-hand detail inspection pane for expanded viewports (ADR-019).
class _CommitHistoryDetailPane extends ConsumerWidget {
  const _CommitHistoryDetailPane({
    required this.owner,
    required this.slug,
    required this.commitHash,
    required this.isOwner,
  });

  final String owner;
  final String slug;
  final String? commitHash;
  final bool isOwner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    if (commitHash == null) {
      return Center(
        child: Text(
          l10n.timelineSelectCommitPrompt,
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      );
    }

    final detailAsync = ref.watch(
      commitDetailControllerProvider(owner, slug, commitHash!),
    );

    return detailAsync.when(
      loading: () => const Center(child: GgLoadingIndicator()),
      error: (err, _) => Center(
        child: GgErrorState(
          title: 'Error',
          message: err.toString(),
          onRetry: () => ref.refresh(
            commitDetailControllerProvider(owner, slug, commitHash!),
          ),
        ),
      ),
      data: (detailState) {
        final commit = detailState.commit;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(GastroSpacing.lgValue),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Headline
              Text(
                commit.headline.isNotEmpty
                    ? commit.headline
                    : commit.rawMessage,
                style: context.text.headlineSmall?.copyWith(
                  fontFamily: GastroTypography.fontFamilyFraunces,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: GastroSpacing.smValue),

              // Header actions & badges
              Wrap(
                spacing: GastroSpacing.smValue,
                runSpacing: GastroSpacing.xsValue,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ChefChip(
                    handle: owner,
                    onTap: () => context.push(AppRoutes.user(owner)),
                  ),
                  CommitHash(hash: commit.hash),
                  GgButton(
                    label: l10n.actionStartVariant,
                    variant: GgButtonVariant.secondary,
                    icon: const Icon(Icons.call_split_rounded, size: 16),
                    onPressed: () {
                      if (isOwner) {
                        showCreateVariantSheet(
                          context,
                          owner: owner,
                          slug: slug,
                          sourceCommitId: commit.id,
                        );
                      } else {
                        showRequireAuthSheet(
                          context,
                          returnUri: '/$owner/$slug/commits/${commit.hash}',
                        );
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: GastroSpacing.mdValue),

              // Tasting note callout
              if (commit.tastingNote != null &&
                  commit.tastingNote!.trim().isNotEmpty) ...[
                TastingNoteCallout(tastingNote: commit.tastingNote!),
                const SizedBox(height: GastroSpacing.mdValue),
              ],

              // Culinary Visual Diff Card vs parent
              if (detailState.diff != null) ...[
                CulinaryVisualDiffCard(diff: detailState.diff!),
              ] else ...[
                _buildRootCommitCard(context),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildRootCommitCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(GastroSpacing.mdValue),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(context.tokens.radius.md),
        border: Border.all(
          color: context.colors.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.eco_outlined, size: 20, color: context.colors.secondary),
          const SizedBox(width: GastroSpacing.smValue),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Original Recipe (First Commit)',
                  style: context.text.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: GastroSpacing.xxsValue),
                Text(
                  'This is the root iteration of the recipe. All subsequent tweaks diverge from this foundation.',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
