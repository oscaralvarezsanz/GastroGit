import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/errors/failure_view.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/core/routing/app_routes.dart';
import 'package:gastrogit/design_system/components/containers/gg_chip.dart';
import 'package:gastrogit/design_system/components/illustrations/gg_illustration.dart';
import 'package:gastrogit/design_system/components/navigation/gg_floating_top_bar.dart';
import 'package:gastrogit/design_system/components/states/gg_empty_state.dart';
import 'package:gastrogit/design_system/components/states/gg_error_state.dart';
import 'package:gastrogit/design_system/components/states/gg_skeleton.dart';
import 'package:gastrogit/design_system/layout/max_width_box.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/auth/presentation/widgets/guest_prompt_view.dart';
import 'package:gastrogit/features/moderation/presentation/client_policy_controller.dart';
import 'package:gastrogit/features/profile/presentation/chef_profile_controller.dart';
import 'package:gastrogit/features/profile/presentation/widgets/chef_profile_header.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit/features/recipes/presentation/controllers/my_recipes_controller.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/recipe_card.dart';
import 'package:image_picker/image_picker.dart';

/// Screen representing the signed-in chef's profile tab (ADR-014, ADR-018, ADR-019).
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({this.imagePicker, super.key});

  /// Optional [ImagePicker] override for testing avatar upload flows.
  final ImagePicker? imagePicker;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final l10n = context.l10n;

    final settingsOverlay = Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: GgFloatingTopBar(
        showBack: false,
        trailing: GgFloatingIconButton(
          icon: const Icon(Icons.settings_outlined),
          tooltip: l10n.settingsTitle,
          onPressed: () => context.push(AppRoutes.settings),
        ),
      ),
    );

    if (authState.isGuest) {
      return Scaffold(
        body: Stack(
          children: [
            SafeArea(
              bottom: false,
              child: GuestPromptView(
                redirectUri: AppRoutes.profile,
                title: l10n.profileGuestTitle,
                description: l10n.profileGuestDescription,
              ),
            ),
            settingsOverlay,
          ],
        ),
      );
    }

    final asyncProfile = ref.watch(chefProfileControllerProvider(null));

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: asyncProfile.when(
              loading: () => _buildLoadingSkeleton(),
              error: (err, stack) => _buildError(context, ref, err),
              data: (state) => _buildContent(context, ref, state),
            ),
          ),
          settingsOverlay,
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
    if (err is AppFailure) {
      return err.toErrorState(
        context: context,
        onRetry: () =>
            ref.read(chefProfileControllerProvider(null).notifier).refresh(),
      );
    }
    final l10n = context.l10n;
    return GgErrorState(
      title: l10n.errorGeneric,
      message: err.toString(),
      onRetry: () =>
          ref.read(chefProfileControllerProvider(null).notifier).refresh(),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    ChefProfileState state,
  ) {
    final l10n = context.l10n;
    final mediaEnabled = ref.watch(mediaEnabledProvider);
    final filtered = state.filteredRecipes;

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.extentAfter < 200) {
          ref.read(chefProfileControllerProvider(null).notifier).loadNextPage();
        }
        return false;
      },
      child: RefreshIndicator(
        onRefresh: () =>
            ref.read(chefProfileControllerProvider(null).notifier).refresh(),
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
                      // Chef Header
                      ChefProfileHeader(
                        profile: state.profile,
                        isOwnProfile: true,
                        onSettingsTap: () => context.push(AppRoutes.settings),
                        onNewRecipeTap: () => context.push(AppRoutes.newRecipe),
                        onAvatarTap: mediaEnabled
                            ? () => showEditChefAvatarSheet(
                                context,
                                ref,
                                controllerHandle: null,
                                hasExistingAvatar: state.profile.avatar != null,
                                imagePicker: imagePicker,
                              )
                            : null,
                        isUploadingAvatar: state.isUpdatingAvatar,
                        avatarUploadProgress: state.avatarUploadProgress,
                        recipeCount: state.recipes.length,
                      ),
                      const SizedBox(height: GastroSpacing.xlValue),

                      // Section Header & Filter Chips
                      if (state.recipes.isNotEmpty) ...[
                        Text(
                          l10n.profileRecipesSection,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: GastroSpacing.smValue),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              GgChip(
                                label: l10n.profileFilterAll(state.allCount),
                                selected:
                                    state.filter == RecipeVisibilityFilter.all,
                                onSelected: (_) => ref
                                    .read(
                                      chefProfileControllerProvider(
                                        null,
                                      ).notifier,
                                    )
                                    .setFilter(RecipeVisibilityFilter.all),
                              ),
                              const SizedBox(width: GastroSpacing.smValue),
                              GgChip(
                                label: l10n.profileFilterPublic(
                                  state.publicCount,
                                ),
                                selected:
                                    state.filter ==
                                    RecipeVisibilityFilter.publicOnly,
                                onSelected: (_) => ref
                                    .read(
                                      chefProfileControllerProvider(
                                        null,
                                      ).notifier,
                                    )
                                    .setFilter(
                                      RecipeVisibilityFilter.publicOnly,
                                    ),
                              ),
                              const SizedBox(width: GastroSpacing.smValue),
                              GgChip(
                                label: l10n.profileFilterPrivate(
                                  state.privateCount,
                                ),
                                selected:
                                    state.filter ==
                                    RecipeVisibilityFilter.privateOnly,
                                onSelected: (_) => ref
                                    .read(
                                      chefProfileControllerProvider(
                                        null,
                                      ).notifier,
                                    )
                                    .setFilter(
                                      RecipeVisibilityFilter.privateOnly,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: GastroSpacing.lgValue),
                      ],

                      // Recipes List or Empty State
                      if (state.recipes.isEmpty)
                        GgEmptyState(
                          illustration: GgIllustrationType.emptyRecipes,
                          title: l10n.profileMyRecipesEmptyTitle,
                          message: l10n.profileMyRecipesEmptyMessage,
                          actionLabel: l10n.actionNewRecipe,
                          onAction: () => context.push(AppRoutes.newRecipe),
                        )
                      else if (filtered.isEmpty)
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
                      else if (isWide)
                        ..._buildTwoColumnRecipes(context, filtered)
                      else
                        ..._buildSingleColumnRecipes(context, filtered),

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
          showVisibility: true,
          onTap: () =>
              context.push(AppRoutes.recipe(recipe.ownerHandle, recipe.slug)),
          onOwnerTap: () =>
              context.push(AppRoutes.userProfile(recipe.ownerHandle)),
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
                  showVisibility: true,
                  onTap: () => context.push(
                    AppRoutes.recipe(first.ownerHandle, first.slug),
                  ),
                  onOwnerTap: () =>
                      context.push(AppRoutes.userProfile(first.ownerHandle)),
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
                        onOwnerTap: () => context.push(
                          AppRoutes.userProfile(second.ownerHandle),
                        ),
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
