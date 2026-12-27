import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/core/routing/app_routes.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/feedback/gg_snackbar.dart';
import 'package:gastrogit/design_system/components/gg_tone.dart';
import 'package:gastrogit/design_system/components/navigation/gg_floating_top_bar.dart';
import 'package:gastrogit/design_system/components/overlays/gg_dialog.dart';
import 'package:gastrogit/design_system/components/states/gg_error_state.dart';
import 'package:gastrogit/design_system/components/states/gg_loading_indicator.dart';
import 'package:gastrogit/design_system/domain/branch_pill.dart';
import 'package:gastrogit/features/recipes/presentation/branches/create_variant_sheet.dart';
import 'package:gastrogit/features/recipes/presentation/branches/variant_switcher_sheet.dart';
import 'package:gastrogit/design_system/domain/chef_chip.dart';
import 'package:gastrogit/design_system/domain/gastro_network_image.dart';
import 'package:gastrogit/design_system/domain/ingredient_row.dart';
import 'package:gastrogit/design_system/domain/photo_lightbox.dart';
import 'package:gastrogit/design_system/domain/recipe_address.dart';
import 'package:gastrogit/design_system/domain/visibility_badge.dart';
import 'package:gastrogit/design_system/layout/max_width_box.dart';
import 'package:gastrogit/design_system/theme/theme_context_ext.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';
import 'package:gastrogit/design_system/tokens/gastro_typography.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/auth/presentation/widgets/require_auth_sheet.dart';
import 'package:gastrogit/features/moderation/presentation/report_recipe_sheet.dart';
import 'package:gastrogit/features/recipes/presentation/controllers/recipe_detail_controller.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/connected_step_card.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/cooking_metadata_bar.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/scaling_and_bakers_bar.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/tasting_note_callout.dart';
import 'package:go_router/go_router.dart';

/// Production screen for recipe detail routes (/:owner/:slug and /:owner/:slug/tree/:branch) (ADR-019).
class RecipeDetailScreen extends ConsumerWidget {
  const RecipeDetailScreen({
    required this.owner,
    required this.slug,
    this.branch,
    super.key,
  });

  final String owner;
  final String slug;
  final String? branch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stateAsync = ref.watch(
      recipeDetailControllerProvider(owner, slug, branch),
    );
    final controller = ref.read(
      recipeDetailControllerProvider(owner, slug, branch).notifier,
    );
    final authState = ref.watch(authControllerProvider);
    final isOwner = authState.currentUserHandle == owner;
    final l10n = context.l10n;

    return Scaffold(
      body: Column(
        children: [
          GgFloatingTopBar(
            onBack: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.explore);
              }
            },
            trailing:
                stateAsync.valueOrNull != null &&
                    (isOwner || stateAsync.valueOrNull!.recipe.summary.isPublic)
                ? GgFloatingPill(
                    child: PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert_rounded),
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      onSelected: (value) async {
                        if (value == 'visibility') {
                          final ok = await controller.toggleVisibility();
                          if (ok && context.mounted) {
                            showGgSnackbar(
                              context,
                              message: l10n.recipeVisibilityUpdated,
                              tone: GgTone.success,
                            );
                          }
                        } else if (value == 'delete') {
                          await showGgDialog<void>(
                            context: context,
                            title: l10n.deleteRecipeDialogTitle,
                            content: Text(l10n.deleteRecipeDialogMessage),
                            destructive: true,
                            primaryAction: GgButton(
                              label: l10n.actionDelete,
                              variant: GgButtonVariant.destructive,
                              onPressed: () async {
                                Navigator.pop(context);
                                final ok = await controller.deleteRecipe();
                                if (ok && context.mounted) {
                                  showGgSnackbar(
                                    context,
                                    message: l10n.recipeDeletedMessage,
                                    tone: GgTone.neutral,
                                  );
                                  context.go(AppRoutes.myRecipes);
                                }
                              },
                            ),
                            secondaryAction: GgButton(
                              label: l10n.actionCancel,
                              variant: GgButtonVariant.ghost,
                              onPressed: () => Navigator.pop(context),
                            ),
                          );
                        } else if (value == 'report') {
                          if (!authState.isAuthenticated) {
                            await showRequireAuthSheet(
                              context,
                              title: l10n.requireAuthReportTitle,
                              description: l10n.requireAuthReportPitch,
                              returnUri: AppRoutes.recipe(owner, slug),
                            );
                            return;
                          }
                          await showReportRecipeSheet(
                            context,
                            ownerHandle: owner,
                            recipeSlug: slug,
                          );
                        }
                      },
                      itemBuilder: (context) {
                        final state = stateAsync.valueOrNull!;
                        if (!isOwner) {
                          return [
                            PopupMenuItem(
                              value: 'report',
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.flag_outlined, size: 18),
                                  const SizedBox(width: 8),
                                  Text(l10n.actionReportRecipe),
                                ],
                              ),
                            ),
                          ];
                        }
                        return [
                          PopupMenuItem(
                            value: 'visibility',
                            child: Text(
                              state.recipe.summary.isPublic
                                  ? l10n.actionMakePrivate
                                  : l10n.actionMakePublic,
                            ),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Text(
                              l10n.actionDeleteRecipe,
                              style: TextStyle(color: context.colors.error),
                            ),
                          ),
                        ];
                      },
                    ),
                  )
                : null,
          ),
          Expanded(
            child: stateAsync.when(
              loading: () => const Center(child: GgLoadingIndicator()),
              error: (err, _) => Center(
                child: GgErrorState(
                  title: l10n.errorGeneric,
                  message: err.toString(),
                  onRetry: () => ref.refresh(
                    recipeDetailControllerProvider(owner, slug, branch),
                  ),
                ),
              ),
              data: (state) {
                final isExpanded = MediaQuery.sizeOf(context).width >= 1024;
                final scaledSnapshot = state.scaledSnapshot;
                final heroCoverPhoto =
                    state.headCommit.snapshot.coverPhoto ??
                    (state.activeBranch.isDefault
                        ? state.recipe.summary.coverPhoto
                        : null);

                // Header widget: optional hero photo + friendly title above RecipeAddress
                final headerWidget = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (heroCoverPhoto != null) ...[
                      AspectRatio(
                        aspectRatio: 16 / 9,
                        child: GastroNetworkImage(
                          media: heroCoverPhoto,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          borderRadius: context.tokens.radius.mdBorder,
                          onTap: () => PhotoLightbox.show(
                            context,
                            media: heroCoverPhoto,
                          ),
                        ),
                      ),
                      if (heroCoverPhoto.altText != null &&
                          heroCoverPhoto.altText!.trim().isNotEmpty) ...[
                        const SizedBox(height: GastroSpacing.xsValue),
                        Text(
                          heroCoverPhoto.altText!.trim(),
                          style: context.text.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: GastroSpacing.mdValue),
                    ],
                    Text(
                      state.recipe.summary.name,
                      style: const TextStyle(
                        fontFamily: GastroTypography.fontFamilyFraunces,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: GastroSpacing.xsValue),
                    RecipeAddress(
                      ownerHandle: owner,
                      slug: slug,
                      onOwnerTap: () => context.push(AppRoutes.user(owner)),
                    ),
                    if (state.recipe.summary.description != null &&
                        state.recipe.summary.description!.isNotEmpty) ...[
                      const SizedBox(height: GastroSpacing.smValue),
                      Text(
                        state.recipe.summary.description!,
                        style: context.text.bodyLarge?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: GastroSpacing.mdValue),
                    Wrap(
                      spacing: GastroSpacing.smValue,
                      runSpacing: GastroSpacing.xsValue,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        ChefChip(
                          handle: owner,
                          avatar: state.recipe.summary.ownerAvatar,
                          onTap: () => context.push(AppRoutes.user(owner)),
                        ),
                        VisibilityBadge(
                          isPublic: state.recipe.summary.isPublic,
                        ),
                      ],
                    ),
                    const SizedBox(height: GastroSpacing.mdValue),
                    // Variant / Branch bar
                    Wrap(
                      spacing: GastroSpacing.smValue,
                      runSpacing: GastroSpacing.smValue,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        BranchPill(
                          branch: state.activeBranch,
                          showVariantPrefix: true,
                          onTap: () {
                            showVariantSwitcher(
                              context,
                              owner: owner,
                              slug: slug,
                              activeBranch: state.activeBranch,
                              isOwner: isOwner,
                              currentCommitHash:
                                  state.activeBranch.headCommitId ??
                                  state.headCommit.id,
                            );
                          },
                        ),
                        if (isOwner)
                          GgButton(
                            label: l10n.actionStartVariant,
                            variant: GgButtonVariant.secondary,
                            icon: const Icon(
                              Icons.call_split_rounded,
                              size: 16,
                            ),
                            onPressed: () {
                              showCreateVariantSheet(
                                context,
                                owner: owner,
                                slug: slug,
                                sourceCommitId:
                                    state.activeBranch.headCommitId ??
                                    state.headCommit.id,
                                sourceBranchName: state.activeBranch.name,
                              );
                            },
                          ),
                        GgButton(
                          label: l10n.actionTimelineHistory,
                          variant: GgButtonVariant.secondary,
                          icon: const Icon(Icons.history_rounded, size: 16),
                          onPressed: () {
                            final b = Uri.encodeComponent(
                              state.activeBranch.name,
                            );
                            context.push('/$owner/$slug/history?branch=$b');
                          },
                        ),
                        if (isOwner)
                          GgButton(
                            label: l10n.actionEditDish,
                            icon: const Icon(Icons.edit_outlined, size: 16),
                            onPressed: () {
                              context.push(
                                AppRoutes.editRecipe(
                                  owner,
                                  slug,
                                  branch: state.activeBranch.name,
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  ],
                );

                // Scaling & Baker's bar widget
                final scalingBar = ScalingAndBakersBar(
                  currentMultiplier: state.multiplier,
                  currentServings: state.servings,
                  baseServings: state.headCommit.snapshot.metadata.servings,
                  hasMassAnchor: state.hasMassAnchor,
                  isBakersPercentageActive: state.isBakersPercentageActive,
                  onMultiplierSelected: controller.setMultiplier,
                  onServingsChanged: controller.setServings,
                  onResetScaling: controller.resetScaling,
                  onToggleBakersPercentage: controller.toggleBakersPercentage,
                );

                // Ingredients section widget
                final ingredientsSection = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.sectionIngredients,
                      style: context.text.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: context.colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: GastroSpacing.smValue),
                    ...scaledSnapshot.ingredients.map(
                      (ing) => IngredientRow(
                        ingredient: ing,
                        bakersPercentage: state.bakersPercentages[ing.slug],
                      ),
                    ),
                  ],
                );

                // Steps / Method section widget
                final stepsSection = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.sectionMethod,
                      style: context.text.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: context.colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: GastroSpacing.smValue),
                    ...scaledSnapshot.steps.map(
                      (step) => Padding(
                        padding: const EdgeInsets.only(
                          bottom: GastroSpacing.smValue,
                        ),
                        child: ConnectedStepCard(
                          step: step,
                          currentIngredients: scaledSnapshot.ingredients,
                        ),
                      ),
                    ),
                  ],
                );

                // Tasting note widget if present
                final tastingNoteWidget = state.headCommit.tastingNote != null
                    ? Padding(
                        padding: const EdgeInsets.only(
                          bottom: GastroSpacing.mdValue,
                        ),
                        child: TastingNoteCallout(
                          tastingNote: state.headCommit.tastingNote!,
                        ),
                      )
                    : const SizedBox.shrink();

                return MaxWidthBox(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(GastroSpacing.mdValue),
                    child: isExpanded
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Left Pane: Sticky / Column Ingredients + Scaling
                              SizedBox(
                                width: 380,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    scalingBar,
                                    const SizedBox(
                                      height: GastroSpacing.mdValue,
                                    ),
                                    const Divider(),
                                    const SizedBox(
                                      height: GastroSpacing.mdValue,
                                    ),
                                    ingredientsSection,
                                  ],
                                ),
                              ),
                              const SizedBox(width: GastroSpacing.xlValue),
                              // Right Pane: Header, Metadata, Tasting Note, Steps
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    headerWidget,
                                    const SizedBox(
                                      height: GastroSpacing.lgValue,
                                    ),
                                    CookingMetadataBar(
                                      metadata: scaledSnapshot.metadata,
                                    ),
                                    const SizedBox(
                                      height: GastroSpacing.mdValue,
                                    ),
                                    tastingNoteWidget,
                                    const SizedBox(
                                      height: GastroSpacing.mdValue,
                                    ),
                                    stepsSection,
                                  ],
                                ),
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              headerWidget,
                              const SizedBox(height: GastroSpacing.mdValue),
                              CookingMetadataBar(
                                metadata: scaledSnapshot.metadata,
                              ),
                              const SizedBox(height: GastroSpacing.mdValue),
                              scalingBar,
                              const SizedBox(height: GastroSpacing.mdValue),
                              tastingNoteWidget,
                              const SizedBox(height: GastroSpacing.mdValue),
                              ingredientsSection,
                              const SizedBox(height: GastroSpacing.lgValue),
                              stepsSection,
                            ],
                          ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
