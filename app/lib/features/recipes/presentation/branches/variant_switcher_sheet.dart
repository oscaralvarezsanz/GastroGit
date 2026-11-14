import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/core/routing/app_routes.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/buttons/gg_icon_button.dart';
import 'package:gastrogit/design_system/components/feedback/gg_snackbar.dart';
import 'package:gastrogit/design_system/components/gg_tone.dart';
import 'package:gastrogit/design_system/components/overlays/gg_bottom_sheet.dart';
import 'package:gastrogit/design_system/components/overlays/gg_dialog.dart';
import 'package:gastrogit/design_system/components/states/gg_loading_indicator.dart';
import 'package:gastrogit/design_system/domain/branch_pill.dart';
import 'package:gastrogit/design_system/domain/formatters/branch_label_formatter.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/design_system/theme/theme_context_ext.dart';
import 'package:gastrogit/design_system/tokens/gastro_breakpoints.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';
import 'package:gastrogit/features/recipes/presentation/branches/branches_controller.dart';
import 'package:gastrogit/features/recipes/presentation/branches/create_variant_sheet.dart';

/// Opens the variant switcher sheet or dialog (ADR-012, ADR-019 §6).
Future<void> showVariantSwitcher(
  BuildContext context, {
  required String owner,
  required String slug,
  required BranchView activeBranch,
  required bool isOwner,
  required String currentCommitHash,
  void Function(BranchView branch)? onBranchSelected,
}) async {
  final windowSize = WindowSize.of(context);
  final isCompact = windowSize == WindowSize.compact;
  final reduceMotion = MediaQuery.disableAnimationsOf(context);

  if (isCompact) {
    await showGgBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SingleChildScrollView(
        child: VariantSwitcherSheet(
          owner: owner,
          slug: slug,
          activeBranch: activeBranch,
          isOwner: isOwner,
          currentCommitHash: currentCommitHash,
          onBranchSelected: onBranchSelected,
        ),
      ),
    );
  } else {
    Widget contentBuilder(BuildContext ctx) => Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(ctx.tokens.radius.lg),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          child: VariantSwitcherSheet(
            owner: owner,
            slug: slug,
            activeBranch: activeBranch,
            isOwner: isOwner,
            currentCommitHash: currentCommitHash,
            onBranchSelected: onBranchSelected,
          ),
        ),
      ),
    );

    if (reduceMotion) {
      await showGeneralDialog<void>(
        context: context,
        barrierDismissible: true,
        barrierLabel: MaterialLocalizations.of(
          context,
        ).modalBarrierDismissLabel,
        transitionDuration: Duration.zero,
        pageBuilder: (ctx, anim, secAnim) => contentBuilder(ctx),
        transitionBuilder: (ctx, anim, secAnim, child) => child,
      );
    } else {
      await showDialog<void>(context: context, builder: contentBuilder);
    }
  }
}

/// Content widget displaying recipe variants and switcher actions.
class VariantSwitcherSheet extends ConsumerWidget {
  const VariantSwitcherSheet({
    super.key,
    required this.owner,
    required this.slug,
    required this.activeBranch,
    required this.isOwner,
    required this.currentCommitHash,
    this.onBranchSelected,
  });

  final String owner;
  final String slug;
  final BranchView activeBranch;
  final bool isOwner;
  final String currentCommitHash;
  final void Function(BranchView branch)? onBranchSelected;

  Future<void> _handleDelete(
    BuildContext context,
    WidgetRef ref,
    BranchView branch,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showGgDialog<bool>(
      context: context,
      title: l10n.deleteVariantDialogTitle,
      destructive: true,
      content: Text(l10n.deleteVariantDialogMessage(branch.name)),
      primaryAction: GgButton(
        label: l10n.deleteVariantConfirmButton,
        variant: GgButtonVariant.destructive,
        onPressed: () => Navigator.of(context).pop(true),
      ),
      secondaryAction: GgButton(
        label: l10n.actionCancel,
        variant: GgButtonVariant.secondary,
        onPressed: () => Navigator.of(context).pop(false),
      ),
    );

    if (confirmed == true && context.mounted) {
      final controller = ref.read(
        branchesControllerProvider(owner, slug).notifier,
      );
      final res = await controller.deleteBranch(branchName: branch.name);
      if (context.mounted && res is Ok) {
        showGgSnackbar(
          context,
          message: l10n.deleteVariantSuccessMessage(branch.name),
          tone: GgTone.success,
        );
        if (branch.name == activeBranch.name) {
          Navigator.of(context).pop();
          final target = AppRoutes.recipe(owner, slug);
          if (context.canPop()) {
            context.pushReplacement(target);
          } else {
            context.go(target);
          }
        }
      }
    }
  }

  void _handleSelect(BuildContext context, BranchView branch) {
    if (branch.name == activeBranch.name) return;
    Navigator.of(context).pop();
    if (onBranchSelected != null) {
      onBranchSelected!(branch);
      return;
    }
    final target = branch.isDefault
        ? AppRoutes.recipe(owner, slug)
        : AppRoutes.recipeBranch(owner, slug, branch.name);
    if (context.canPop()) {
      context.pushReplacement(target);
    } else {
      context.go(target);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final spacing = context.tokens.spacing;
    final branchesAsync = ref.watch(branchesControllerProvider(owner, slug));

    return Padding(
      padding: EdgeInsets.all(spacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.recipeVariantsTitle,
            style: context.text.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: spacing.xs),
          Text(
            l10n.recipeVariantsSubtitle,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          SizedBox(height: spacing.md),
          branchesAsync.when(
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(GastroSpacing.xlValue),
                child: GgLoadingIndicator(),
              ),
            ),
            error: (err, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(GastroSpacing.mdValue),
                child: Text(
                  err.toString(),
                  style: TextStyle(color: context.colors.error),
                ),
              ),
            ),
            data: (branches) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final branch in branches) ...[
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: spacing.xs),
                      child: InkWell(
                        onTap: () => _handleSelect(context, branch),
                        borderRadius: BorderRadius.circular(
                          context.tokens.radius.sm,
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: spacing.sm,
                            vertical: spacing.xs,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      spacing: spacing.sm,
                                      runSpacing: spacing.xs,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Text(
                                          BranchLabelFormatter.displayName(
                                            branch.name,
                                            l10n,
                                            isDefault: branch.isDefault,
                                          ),
                                          style: context.text.titleSmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                        BranchPill(
                                          branch: branch,
                                          compactGitOnly: true,
                                          selected:
                                              branch.name == activeBranch.name,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      branch.isDefault
                                          ? l10n.labelBaseRecipeDescription
                                          : l10n.labelExperimentalVariant,
                                      style: context.text.bodySmall?.copyWith(
                                        color: context.colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (branch.name == activeBranch.name)
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: spacing.xs,
                                  ),
                                  child: Icon(
                                    Icons.check_rounded,
                                    size: 20,
                                    color: context.colors.primary,
                                  ),
                                ),
                              if (isOwner && !branch.isDefault)
                                GgIconButton(
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    size: 20,
                                  ),
                                  semanticLabel: l10n.deleteVariantLabel(
                                    branch.name,
                                  ),
                                  tooltip: l10n.deleteVariantLabel(branch.name),
                                  onPressed: () =>
                                      _handleDelete(context, ref, branch),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
          if (isOwner) ...[
            SizedBox(height: spacing.lg),
            GgButton(
              label: l10n.actionStartNewVariant,
              icon: const Icon(Icons.add_rounded, size: 18),
              expand: true,
              onPressed: () {
                Navigator.of(context).pop();
                showCreateVariantSheet(
                  context,
                  owner: owner,
                  slug: slug,
                  sourceCommitId:
                      activeBranch.headCommitId ?? currentCommitHash,
                  sourceBranchName: activeBranch.name,
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
