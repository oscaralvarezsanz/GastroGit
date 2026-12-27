import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/core/routing/app_routes.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/feedback/gg_snackbar.dart';
import 'package:gastrogit/design_system/components/gg_tone.dart';
import 'package:gastrogit/design_system/components/navigation/gg_floating_top_bar.dart';
import 'package:gastrogit/design_system/components/states/gg_error_state.dart';
import 'package:gastrogit/design_system/components/states/gg_loading_indicator.dart';
import 'package:gastrogit/design_system/domain/chef_chip.dart';
import 'package:gastrogit/design_system/domain/gastro_network_image.dart';
import 'package:gastrogit/design_system/domain/ingredient_row.dart';
import 'package:gastrogit/design_system/domain/photo_lightbox.dart';
import 'package:gastrogit/design_system/domain/recipe_address.dart';
import 'package:gastrogit/design_system/layout/max_width_box.dart';
import 'package:gastrogit/design_system/theme/theme_context_ext.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';
import 'package:gastrogit/design_system/tokens/gastro_typography.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/auth/presentation/widgets/require_auth_sheet.dart';
import 'package:gastrogit/features/recipes/domain/models/commit_detail.dart';
import 'package:gastrogit/features/recipes/presentation/branches/create_variant_sheet.dart';
import 'package:gastrogit/features/recipes/presentation/controllers/commit_detail_controller.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/connected_step_card.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/cooking_metadata_bar.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/culinary_visual_diff_card.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/scaling_and_bakers_bar.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/tasting_note_callout.dart';
import 'package:go_router/go_router.dart';

/// Screen displaying a historical commit snapshot and culinary visual diff (ADR-019).
class CommitDetailScreen extends ConsumerWidget {
  const CommitDetailScreen({
    required this.owner,
    required this.slug,
    required this.hash,
    super.key,
  });

  final String owner;
  final String slug;
  final String hash;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stateAsync = ref.watch(
      commitDetailControllerProvider(owner, slug, hash),
    );
    final controller = ref.read(
      commitDetailControllerProvider(owner, slug, hash).notifier,
    );
    final l10n = context.l10n;
    final authState = ref.watch(authControllerProvider);
    final isOwner = authState.currentUserHandle == owner;

    return Scaffold(
      body: Column(
        children: [
          GgFloatingTopBar(
            onBack: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.history(owner, slug));
              }
            },
          ),
          Expanded(
            child: stateAsync.when(
              loading: () => const Center(child: GgLoadingIndicator()),
              error: (error, _) => Center(
                child: GgErrorState(
                  title: 'Error',
                  message: error.toString(),
                  onRetry: () => ref.refresh(
                    commitDetailControllerProvider(owner, slug, hash),
                  ),
                ),
              ),
              data: (state) {
                final commit = state.commit;
                final shortHash = commit.hash.length > 7
                    ? commit.hash.substring(0, 7)
                    : commit.hash;

                return MaxWidthBox(
                  maxWidth: 1280,
                  padding: const EdgeInsets.all(GastroSpacing.mdValue),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isTwoColumn = constraints.maxWidth >= 1024;

                      final leftColumn = Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Dual-layer header
                          _buildHeader(
                            context,
                            commit,
                            shortHash,
                            isOwner: isOwner,
                          ),
                          if (commit.tastingNote != null &&
                              commit.tastingNote!.trim().isNotEmpty) ...[
                            const SizedBox(height: GastroSpacing.mdValue),
                            TastingNoteCallout(
                              tastingNote: commit.tastingNote!,
                            ),
                          ],
                          const SizedBox(height: GastroSpacing.mdValue),
                          if (state.diff != null) ...[
                            CulinaryVisualDiffCard(diff: state.diff!),
                          ] else ...[
                            _buildRootCommitCard(context),
                          ],
                        ],
                      );

                      final coverPhoto = commit.snapshot.coverPhoto;
                      final rightColumn = Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildSnapshotPreviewHeader(context),
                          if (coverPhoto != null) ...[
                            const SizedBox(height: GastroSpacing.smValue),
                            AspectRatio(
                              aspectRatio: 16 / 9,
                              child: GastroNetworkImage(
                                media: coverPhoto,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                borderRadius: context.tokens.radius.mdBorder,
                                onTap: () => PhotoLightbox.show(
                                  context,
                                  media: coverPhoto,
                                ),
                              ),
                            ),
                            if (coverPhoto.altText != null &&
                                coverPhoto.altText!.trim().isNotEmpty) ...[
                              const SizedBox(height: GastroSpacing.xsValue),
                              Text(
                                coverPhoto.altText!.trim(),
                                style: context.text.bodySmall?.copyWith(
                                  color: context.colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                          const SizedBox(height: GastroSpacing.smValue),
                          CookingMetadataBar(
                            metadata: state.scaledSnapshot.metadata,
                          ),
                          const SizedBox(height: GastroSpacing.mdValue),
                          ScalingAndBakersBar(
                            currentMultiplier: state.multiplier,
                            currentServings: state.servings,
                            baseServings: commit.snapshot.metadata.servings,
                            hasMassAnchor: state.hasMassAnchor,
                            isBakersPercentageActive:
                                state.isBakersPercentageActive,
                            onMultiplierSelected: controller.setMultiplier,
                            onServingsChanged: controller.setServings,
                            onToggleBakersPercentage:
                                controller.toggleBakersPercentage,
                            onResetScaling: () => controller.setMultiplier(1.0),
                          ),
                          const SizedBox(height: GastroSpacing.mdValue),
                          // Ingredients
                          Text(
                            l10n.sectionIngredients,
                            style: context.text.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: GastroSpacing.xsValue),
                          ...state.scaledSnapshot.ingredients.map(
                            (ing) => IngredientRow(
                              ingredient: ing,
                              bakersPercentage:
                                  state.bakersPercentages[ing.slug],
                            ),
                          ),
                          const SizedBox(height: GastroSpacing.lgValue),
                          // Method
                          Text(
                            l10n.sectionMethod,
                            style: context.text.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: GastroSpacing.smValue),
                          ...state.scaledSnapshot.steps.map(
                            (step) => Padding(
                              padding: const EdgeInsets.only(
                                bottom: GastroSpacing.smValue,
                              ),
                              child: ConnectedStepCard(
                                step: step,
                                currentIngredients:
                                    state.scaledSnapshot.ingredients,
                              ),
                            ),
                          ),
                        ],
                      );

                      if (isTwoColumn) {
                        return SingleChildScrollView(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 5, child: leftColumn),
                              const SizedBox(width: GastroSpacing.xlValue),
                              Expanded(flex: 6, child: rightColumn),
                            ],
                          ),
                        );
                      }

                      return SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            leftColumn,
                            const SizedBox(height: GastroSpacing.xlValue),
                            const Divider(),
                            const SizedBox(height: GastroSpacing.mdValue),
                            rightColumn,
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    CommitDetail commit,
    String shortHash, {
    required bool isOwner,
  }) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          commit.headline.isNotEmpty ? commit.headline : commit.rawMessage,
          style: context.text.headlineMedium?.copyWith(
            fontFamily: GastroTypography.fontFamilyFraunces,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: GastroSpacing.xsValue),
        InkWell(
          onTap: () => context.go('/$owner/$slug'),
          child: RecipeAddress(ownerHandle: owner, slug: slug),
        ),
        const SizedBox(height: GastroSpacing.smValue),
        Wrap(
          spacing: GastroSpacing.smValue,
          runSpacing: GastroSpacing.xsValue,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ChefChip(
              handle: owner,
              onTap: () => context.push(AppRoutes.user(owner)),
            ),
            InkWell(
              borderRadius: BorderRadius.circular(context.tokens.radius.pill),
              onTap: () {
                Clipboard.setData(ClipboardData(text: commit.hash));
                showGgSnackbar(
                  context,
                  message: 'Hash copied to clipboard: #$shortHash',
                  tone: GgTone.neutral,
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: context.colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(
                    context.tokens.radius.pill,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '#$shortHash',
                      style: context.tokens.mono.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.copy_rounded,
                      size: 13,
                      color: context.colors.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: context.colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(context.tokens.radius.pill),
              ),
              child: Text(
                'Historical snapshot',
                style: context.text.labelSmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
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
      ],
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
                  'Initial recipe creation',
                  style: context.text.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: context.colors.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'This is the root commit of the recipe. There are no prior revisions to diff against.',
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

  Widget _buildSnapshotPreviewHeader(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.restaurant_menu_rounded,
          size: 20,
          color: context.colors.primary,
        ),
        const SizedBox(width: GastroSpacing.xsValue),
        Expanded(
          child: Text(
            'Recipe at this commit',
            style: context.text.titleMedium?.copyWith(
              fontFamily: GastroTypography.fontFamilyFraunces,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
