import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/errors/failure_view.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/core/routing/app_routes.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/containers/gg_chip.dart';
import 'package:gastrogit/design_system/components/illustrations/gg_illustration.dart';
import 'package:gastrogit/design_system/components/states/gg_empty_state.dart';
import 'package:gastrogit/design_system/components/states/gg_error_state.dart';
import 'package:gastrogit/design_system/components/states/gg_skeleton.dart';
import 'package:gastrogit/design_system/layout/max_width_box.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/auth/presentation/widgets/guest_prompt_view.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit/features/recipes/presentation/controllers/my_recipes_controller.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/recipe_card.dart';

/// Screen listing recipes owned by the currently authenticated chef (ADR-018, ADR-019).
class MyRecipesScreen extends ConsumerWidget {
  const MyRecipesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final l10n = context.l10n;

    if (authState.isGuest) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.navMyRecipes)),
        body: GuestPromptView(
          redirectUri: AppRoutes.myRecipes,
          title: l10n.emptyMyRecipesTitle,
          description: l10n.requireAuthPitch,
        ),
      );
    }

    final asyncMyRecipes = ref.watch(myRecipesControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navMyRecipes),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: GastroSpacing.mdValue),
            child: GgButton(
              label: l10n.actionNewRecipe,
              icon: const Icon(Icons.add_rounded),
              onPressed: () => context.push(AppRoutes.newRecipe),
            ),
          ),
        ],
      ),
      body: asyncMyRecipes.when(
        loading: () => _buildLoadingSkeleton(),
        error: (err, stack) => _buildError(context, ref, err),
        data: (state) => _buildContent(context, ref, state),
      ),
    );
  }

  Widget _buildLoadingSkeleton() {
    return SingleChildScrollView(
      child: MaxWidthBox(
        child: Padding(
          padding: const EdgeInsets.all(GastroSpacing.lgValue),
          child: GgSkeletonList(
            count: 3,
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.only(bottom: GastroSpacing.mdValue),
              child: GgSkeleton.box(
                width: double.infinity,
                height: 160.0,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, WidgetRef ref, Object err) {
    if (err is AppFailure) {
      return err.toErrorState(
        context: context,
        onRetry: () => ref.read(myRecipesControllerProvider.notifier).refresh(),
      );
    }
    final l10n = context.l10n;
    return GgErrorState(
      title: l10n.errorGeneric,
      message: err.toString(),
      onRetry: () => ref.read(myRecipesControllerProvider.notifier).refresh(),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    MyRecipesState state,
  ) {
    final l10n = context.l10n;

    // Zero recipes overall
    if (state.items.isEmpty) {
      return GgEmptyState(
        illustration: GgIllustrationType.emptyRecipes,
        title: l10n.emptyMyRecipesTitle,
        message: l10n.emptyMyRecipes,
        actionLabel: l10n.actionNewRecipe,
        onAction: () => context.push(AppRoutes.newRecipe),
      );
    }

    final filtered = state.filteredItems;

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.extentAfter < 200) {
          ref.read(myRecipesControllerProvider.notifier).loadNextPage();
        }
        return false;
      },
      child: RefreshIndicator(
        onRefresh: () =>
            ref.read(myRecipesControllerProvider.notifier).refresh(),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 600;

            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: MaxWidthBox(
                child: Padding(
                  padding: const EdgeInsets.all(GastroSpacing.lgValue),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Filter Chip Bar
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            GgChip(
                              label: '${l10n.filterAll} (${state.allCount})',
                              selected:
                                  state.filter == RecipeVisibilityFilter.all,
                              onSelected: (_) => ref
                                  .read(myRecipesControllerProvider.notifier)
                                  .setFilter(RecipeVisibilityFilter.all),
                            ),
                            const SizedBox(width: GastroSpacing.smValue),
                            GgChip(
                              label:
                                  '${l10n.filterPublic} (${state.publicCount})',
                              selected: state.filter ==
                                  RecipeVisibilityFilter.publicOnly,
                              onSelected: (_) => ref
                                  .read(myRecipesControllerProvider.notifier)
                                  .setFilter(
                                    RecipeVisibilityFilter.publicOnly,
                                  ),
                            ),
                            const SizedBox(width: GastroSpacing.smValue),
                            GgChip(
                              label:
                                  '${l10n.filterPrivate} (${state.privateCount})',
                              selected: state.filter ==
                                  RecipeVisibilityFilter.privateOnly,
                              onSelected: (_) => ref
                                  .read(myRecipesControllerProvider.notifier)
                                  .setFilter(
                                    RecipeVisibilityFilter.privateOnly,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: GastroSpacing.lgValue),

                      // Recipe Items or Filter Empty State
                      if (filtered.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: GastroSpacing.xxlValue,
                          ),
                          child: Center(
                            child: Text(
                              l10n.emptySearch,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                            ),
                          ),
                        )
                      else if (!isWide)
                        ..._buildSingleColumnItems(context, filtered)
                      else
                        ..._buildTwoColumnItems(context, filtered),

                      // Bottom Loader or Inline Retry
                      if (state.isLoadingMore)
                        const Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: GastroSpacing.lgValue,
                          ),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      if (state.loadMoreFailure != null)
                        Padding(
                          padding: const EdgeInsets.only(
                            top: GastroSpacing.mdValue,
                          ),
                          child: GgErrorState.compact(
                            message: l10n.loadMoreError,
                            onRetry: () => ref
                                .read(myRecipesControllerProvider.notifier)
                                .loadNextPage(),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildSingleColumnItems(
    BuildContext context,
    List<RecipeSummary> items,
  ) {
    return [
      for (final recipe in items) ...[
        RecipeCard(
          recipe: recipe,
          showVisibility: true,
          onTap: () =>
              context.push(AppRoutes.recipe(recipe.ownerHandle, recipe.slug)),
          onOwnerTap: () => context.push(AppRoutes.user(recipe.ownerHandle)),
        ),
        const SizedBox(height: GastroSpacing.mdValue),
      ],
    ];
  }

  List<Widget> _buildTwoColumnItems(
    BuildContext context,
    List<RecipeSummary> items,
  ) {
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += 2) {
      final first = items[i];
      final second = (i + 1 < items.length) ? items[i + 1] : null;

      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: GastroSpacing.mdValue),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: RecipeCard(
                  recipe: first,
                  showVisibility: true,
                  onTap: () => context.push(
                    AppRoutes.recipe(first.ownerHandle, first.slug),
                  ),
                  onOwnerTap: () =>
                      context.push(AppRoutes.user(first.ownerHandle)),
                ),
              ),
              const SizedBox(width: GastroSpacing.mdValue),
              Expanded(
                child: second != null
                    ? RecipeCard(
                        recipe: second,
                        showVisibility: true,
                        onTap: () => context.push(
                          AppRoutes.recipe(second.ownerHandle, second.slug),
                        ),
                        onOwnerTap: () =>
                            context.push(AppRoutes.user(second.ownerHandle)),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }
    return rows;
  }
}
