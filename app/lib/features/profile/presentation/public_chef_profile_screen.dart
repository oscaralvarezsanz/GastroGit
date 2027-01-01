import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/errors/failure_view.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/core/routing/app_routes.dart';
import 'package:gastrogit/core/routing/not_found_screen.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/containers/gg_card.dart';
import 'package:gastrogit/design_system/components/feedback/gg_snackbar.dart';
import 'package:gastrogit/design_system/components/gg_tone.dart';
import 'package:gastrogit/design_system/components/illustrations/gg_illustration.dart';
import 'package:gastrogit/design_system/components/navigation/gg_floating_top_bar.dart';
import 'package:gastrogit/design_system/components/overlays/gg_dialog.dart';
import 'package:gastrogit/design_system/components/states/gg_empty_state.dart';
import 'package:gastrogit/design_system/components/states/gg_error_state.dart';
import 'package:gastrogit/design_system/components/states/gg_skeleton.dart';
import 'package:gastrogit/design_system/layout/max_width_box.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/auth/presentation/widgets/require_auth_sheet.dart';
import 'package:gastrogit/features/moderation/presentation/blocked_chefs_controller.dart';
import 'package:gastrogit/features/moderation/presentation/client_policy_controller.dart';
import 'package:gastrogit/features/moderation/presentation/report_recipe_sheet.dart';
import 'package:gastrogit/features/profile/presentation/chef_profile_controller.dart';
import 'package:gastrogit/features/profile/presentation/widgets/chef_profile_header.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/recipe_card.dart';
import 'package:image_picker/image_picker.dart';

/// Screen displaying any chef's public profile and recipes (`/users/:handle`)
/// aligned with ADR-014, ADR-018, and ADR-019.
class PublicChefProfileScreen extends ConsumerWidget {
  const PublicChefProfileScreen({
    required this.handle,
    this.imagePicker,
    super.key,
  });

  /// The chef's unique handle.
  final String handle;

  /// Optional [ImagePicker] override for testing avatar upload flows.
  final ImagePicker? imagePicker;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (AppRoutes.isReservedHandle(handle)) {
      return NotFoundScreen(path: AppRoutes.userProfile(handle));
    }

    final authState = ref.watch(authControllerProvider);
    final isOwnProfile =
        authState.isAuthenticated && authState.handle == handle;

    final asyncProfile = ref.watch(chefProfileControllerProvider(handle));
    final blockedChefs =
        ref.watch(blockedChefsControllerProvider).valueOrNull ?? const [];
    final isBlocked =
        !isOwnProfile && blockedChefs.any((chef) => chef.handle == handle);
    final l10n = context.l10n;

    return Scaffold(
      body: Column(
        children: [
          GgFloatingTopBar(
            title: Text(l10n.profilePublicTitle),
            trailing: !isOwnProfile && asyncProfile.valueOrNull != null
                ? GgFloatingPill(
                    child: PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert_rounded),
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      onSelected: (value) async {
                        if (value == 'report') {
                          if (!authState.isAuthenticated) {
                            await showRequireAuthSheet(
                              context,
                              title: l10n.requireAuthReportChefTitle,
                              description: l10n.requireAuthReportPitch,
                              returnUri: AppRoutes.userProfile(handle),
                            );
                            return;
                          }
                          await showReportChefSheet(
                            context,
                            ownerHandle: handle,
                          );
                        } else if (value == 'block') {
                          if (!authState.isAuthenticated) {
                            await showRequireAuthSheet(
                              context,
                              title: l10n.requireAuthBlockTitle,
                              description: l10n.requireAuthBlockPitch,
                              returnUri: AppRoutes.userProfile(handle),
                            );
                            return;
                          }
                          await _confirmBlockChef(context, ref);
                        } else if (value == 'unblock') {
                          final ok = await ref
                              .read(blockedChefsControllerProvider.notifier)
                              .unblockChef(handle);
                          if (ok && context.mounted) {
                            showGgSnackbar(
                              context,
                              message: l10n.unblockChefSuccess(handle),
                              tone: GgTone.success,
                            );
                          }
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'report',
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.flag_outlined, size: 18),
                              const SizedBox(width: 8),
                              Text(l10n.actionReportChef),
                            ],
                          ),
                        ),
                        if (isBlocked)
                          PopupMenuItem(
                            value: 'unblock',
                            child: Text(l10n.actionUnblock),
                          )
                        else
                          PopupMenuItem(
                            value: 'block',
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.block_outlined,
                                  size: 18,
                                  color: Theme.of(context).colorScheme.error,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  l10n.actionBlockChef(handle),
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  )
                : null,
          ),
          Expanded(
            child: asyncProfile.when(
              loading: () => _buildLoadingSkeleton(),
              error: (err, stack) => _buildError(context, ref, err),
              data: (state) =>
                  _buildContent(context, ref, state, isOwnProfile, isBlocked),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmBlockChef(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    await showGgDialog<void>(
      context: context,
      title: l10n.blockChefDialogTitle(handle),
      content: Text(l10n.blockChefDialogMessage(handle)),
      destructive: true,
      primaryAction: GgButton(
        label: l10n.actionBlockChef(handle),
        variant: GgButtonVariant.destructive,
        onPressed: () async {
          Navigator.of(context).pop();
          final ok = await ref
              .read(blockedChefsControllerProvider.notifier)
              .blockChef(handle);
          if (ok && context.mounted) {
            showGgSnackbar(
              context,
              message: l10n.blockChefSuccess(handle),
              tone: GgTone.neutral,
            );
          }
        },
      ),
      secondaryAction: GgButton(
        label: l10n.actionCancel,
        variant: GgButtonVariant.ghost,
        onPressed: () => Navigator.of(context).pop(),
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
    bool isBlocked,
  ) {
    final l10n = context.l10n;
    final mediaEnabled = ref.watch(mediaEnabledProvider);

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
                        onAvatarTap: isOwnProfile && mediaEnabled
                            ? () => showEditChefAvatarSheet(
                                context,
                                ref,
                                controllerHandle: handle,
                                hasExistingAvatar: state.profile.avatar != null,
                                imagePicker: imagePicker,
                              )
                            : null,
                        isUploadingAvatar: state.isUpdatingAvatar,
                        avatarUploadProgress: state.avatarUploadProgress,
                        recipeCount: state.recipes.length,
                      ),
                      if (isBlocked) ...[
                        const SizedBox(height: GastroSpacing.mdValue),
                        GgCard(
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: GastroSpacing.mdValue,
                            runSpacing: GastroSpacing.smValue,
                            children: [
                              Text(
                                l10n.chefBlockedNotice(handle),
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              GgButton(
                                label: l10n.actionUnblock,
                                variant: GgButtonVariant.secondary,
                                onPressed: () async {
                                  final ok = await ref
                                      .read(
                                        blockedChefsControllerProvider.notifier,
                                      )
                                      .unblockChef(handle);
                                  if (ok && context.mounted) {
                                    showGgSnackbar(
                                      context,
                                      message: l10n.unblockChefSuccess(handle),
                                      tone: GgTone.success,
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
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
