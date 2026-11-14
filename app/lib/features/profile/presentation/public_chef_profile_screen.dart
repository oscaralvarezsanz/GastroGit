import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/errors/failure_view.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/core/routing/app_routes.dart';
import 'package:gastrogit/core/routing/not_found_screen.dart';
import 'package:gastrogit/design_system/components/illustrations/gg_illustration.dart';
import 'package:gastrogit/design_system/components/navigation/gg_floating_top_bar.dart';
import 'package:gastrogit/design_system/components/states/gg_empty_state.dart';
import 'package:gastrogit/design_system/components/states/gg_error_state.dart';
import 'package:gastrogit/design_system/components/states/gg_skeleton.dart';
import 'package:gastrogit/design_system/layout/max_width_box.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/profile/presentation/chef_profile_controller.dart';
import 'package:gastrogit/features/profile/presentation/widgets/chef_profile_header.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/recipe_card.dart';

/// Screen displaying any chef's public profile and recipes (`/users/:handle`)
/// aligned with ADR-014, ADR-018, and ADR-019.
class PublicChefProfileScreen extends ConsumerWidget {
  const PublicChefProfileScreen({required this.handle, super.key});

  /// The chef's unique handle.
  final String handle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (AppRoutes.isReservedHandle(handle)) {
      return NotFoundScreen(path: AppRoutes.userProfile(handle));
    }

    final authState = ref.watch(authControllerProvider);
    final isOwnProfile =
        authState.isAuthenticated && authState.handle == handle;

    final asyncProfile = ref.watch(chefProfileControllerProvider(handle));
    final l10n = context.l10n;

    return Scaffold(
      body: Column(
        children: [
          GgFloatingTopBar(title: Text(l10n.profilePublicTitle)),
          Expanded(
            child: asyncProfile.when(
              loading: () => _buildLoadingSkeleton(),
              error: (err, stack) => _buildError(context, ref, err),
              data: (state) => _buildContent(context, ref, state, isOwnProfile),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingSkeleton() {
    return SingleChildScrollView(
      child: MaxWidthBox(
        child: Padding(
          padding: const EdgeInsets.all(GastroSpacing.lgValue),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GgSkeleton.box(
                width: double.infinity,
                height: 140,
                borderRadius: BorderRadius.circular(16),
              ),
              const SizedBox(height: GastroSpacing.xlValue),
              GgSkeletonList(
                count: 3,
                itemBuilder: (context, index) => Padding(
                  padding: const EdgeInsets.only(bottom: GastroSpacing.mdValue),
                  child: GgSkeleton.box(
                    width: double.infinity,
                    height: 120,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, WidgetRef ref, Object err) {
    if (err is NotFoundFailure) {
      return NotFoundScreen(path: AppRoutes.userProfile(handle));
    }

    if (err is AppFailure) {
      return err.toErrorState(
        context: context,
        onRetry: () =>
            ref.read(chefProfileControllerProvider(handle).notifier).refresh(),
      );
    }

    final l10n = context.l10n;
    return GgErrorState(
      title: l10n.errorGeneric,
      message: err.toString(),
      onRetry: () =>
          ref.read(chefProfileControllerProvider(handle).notifier).refresh(),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    ChefProfileState state,
    bool isOwnProfile,
  ) {
    final l10n = context.l10n;

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.extentAfter < 200) {
          ref
              .read(chefProfileControllerProvider(handle).notifier)
              .loadNextPage();
        }
        return false;
      },
      child: RefreshIndicator(
        onRefresh: () =>
            ref.read(chefProfileControllerProvider(handle).notifier).refresh(),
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
                      // Chef Profile Header Card
                      ChefProfileHeader(
                        profile: state.profile,
                        isOwnProfile: isOwnProfile,
                        onSettingsTap: isOwnProfile
                            ? () => context.push(AppRoutes.settings)
                            : null,
                        onNewRecipeTap: isOwnProfile
                            ? () => context.push(AppRoutes.newRecipe)
                            : null,
                        recipeCount: state.recipes.length,
                      ),
                      const SizedBox(height: GastroSpacing.xlValue),

                      // Section Header
                      Text(
                        l10n.profileRecipesSection,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: GastroSpacing.mdValue),

                      // Public Recipes List or Empty State
                      if (state.recipes.isEmpty)
                        GgEmptyState(
                          illustration: GgIllustrationType.emptyRecipes,
                          title: l10n.profileEmptyRecipesTitle,
                          message: l10n.profileEmptyRecipesMessage,
                        )
                      else if (isWide)
                        ..._buildTwoColumnRecipes(context, state.recipes)
                      else
                        ..._buildSingleColumnRecipes(context, state.recipes),

                      if (state.isLoadingMore)
                        const Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: GastroSpacing.mdValue,
                          ),
                          child: Center(child: CircularProgressIndicator()),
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

  List<Widget> _buildSingleColumnRecipes(
    BuildContext context,
    List<RecipeSummary> items,
  ) {
    return [
      for (final recipe in items) ...[
        RecipeCard(
          recipe: recipe,
          showVisibility: false,
          onTap: () =>
              context.push(AppRoutes.recipe(recipe.ownerHandle, recipe.slug)),
          onOwnerTap: null,
        ),
        const SizedBox(height: GastroSpacing.mdValue),
      ],
    ];
  }

  List<Widget> _buildTwoColumnRecipes(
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
                  showVisibility: false,
                  onTap: () => context.push(
                    AppRoutes.recipe(first.ownerHandle, first.slug),
                  ),
                  onOwnerTap: null,
                ),
              ),
              const SizedBox(width: GastroSpacing.mdValue),
              Expanded(
                child: second != null
                    ? RecipeCard(
                        recipe: second,
                        showVisibility: false,
                        onTap: () => context.push(
                          AppRoutes.recipe(second.ownerHandle, second.slug),
                        ),
                        onOwnerTap: null,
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
