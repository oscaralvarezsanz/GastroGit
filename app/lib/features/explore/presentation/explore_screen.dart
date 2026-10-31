import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/errors/failure_view.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/core/routing/app_routes.dart';
import 'package:gastrogit/design_system/components/illustrations/gg_illustration.dart';
import 'package:gastrogit/design_system/components/inputs/gg_search_field.dart';
import 'package:gastrogit/design_system/components/states/gg_empty_state.dart';
import 'package:gastrogit/design_system/components/states/gg_error_state.dart';
import 'package:gastrogit/design_system/components/states/gg_skeleton.dart';
import 'package:gastrogit/design_system/layout/max_width_box.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';
import 'package:gastrogit/features/explore/presentation/explore_controller.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/recipe_card.dart';

/// Production Explore feed screen with debounced search, responsive grid,
/// infinite cursor pagination, and pull-to-refresh (ADR-017, ADR-018, ADR-019).
class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    ref.read(exploreControllerProvider.notifier).setQuery('');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final asyncFeed = ref.watch(exploreControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.appName),
            Text(
              l10n.appTagline,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Pinned Top Search Field
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: GastroSpacing.lgValue,
              vertical: GastroSpacing.smValue,
            ),
            child: MaxWidthBox(
              child: GgSearchField(
                controller: _searchController,
                hint: l10n.exploreSearchHint,
                onChanged: (q) =>
                    ref.read(exploreControllerProvider.notifier).setQuery(q),
                onClear: _clearSearch,
              ),
            ),
          ),

          // Main Feed Area
          Expanded(
            child: asyncFeed.when(
              loading: () => _buildLoadingSkeleton(),
              error: (err, stack) => _buildInitialError(err),
              data: (feedState) => _buildFeed(feedState),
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
          child: GgSkeletonList(
            count: 4,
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

  Widget _buildInitialError(Object err) {
    if (err is AppFailure) {
      return err.toErrorState(
        context: context,
        onRetry: () => ref.read(exploreControllerProvider.notifier).refresh(),
      );
    }
    final l10n = context.l10n;
    return GgErrorState(
      title: l10n.errorGeneric,
      message: err.toString(),
      onRetry: () => ref.read(exploreControllerProvider.notifier).refresh(),
    );
  }

  Widget _buildFeed(ExploreFeedState feed) {
    final l10n = context.l10n;

    if (feed.items.isEmpty) {
      if (feed.query.isNotEmpty) {
        return GgEmptyState(
          illustration: GgIllustrationType.emptySearch,
          title: l10n.emptySearchTitle,
          message: l10n.emptySearch,
          actionLabel: l10n.actionClear,
          onAction: _clearSearch,
        );
      }
      return GgEmptyState(
        illustration: GgIllustrationType.emptyRecipes,
        title: l10n.exploreEmptyTitle,
        message: l10n.exploreEmptyMessage,
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.extentAfter < 200) {
          ref.read(exploreControllerProvider.notifier).loadNextPage();
        }
        return false;
      },
      child: RefreshIndicator(
        onRefresh: () => ref.read(exploreControllerProvider.notifier).refresh(),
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
                      if (!isWide)
                        ..._buildSingleColumnItems(feed.items)
                      else
                        ..._buildTwoColumnItems(feed.items),

                      // Bottom Loader or Retry Row
                      if (feed.isLoadingMore)
                        const Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: GastroSpacing.lgValue,
                          ),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      if (feed.loadMoreFailure != null)
                        Padding(
                          padding: const EdgeInsets.only(
                            top: GastroSpacing.mdValue,
                          ),
                          child: GgErrorState.compact(
                            message: l10n.loadMoreError,
                            onRetry: () => ref
                                .read(exploreControllerProvider.notifier)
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

  List<Widget> _buildSingleColumnItems(List<RecipeSummary> items) {
    return [
      for (final recipe in items) ...[
        RecipeCard(
          recipe: recipe,
          onTap: () =>
              context.push(AppRoutes.recipe(recipe.ownerHandle, recipe.slug)),
          onOwnerTap: () => context.push(AppRoutes.user(recipe.ownerHandle)),
        ),
        const SizedBox(height: GastroSpacing.mdValue),
      ],
    ];
  }

  List<Widget> _buildTwoColumnItems(List<RecipeSummary> items) {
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
