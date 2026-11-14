import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/core/network/connectivity/offline_banner_host.dart';
import 'package:gastrogit/core/routing/app_routes.dart';
import 'package:gastrogit/core/routing/not_found_screen.dart';
import 'package:gastrogit/core/routing/router_refresh_notifier.dart';
import 'package:gastrogit/core/widgets/env_ribbon.dart';
import 'package:gastrogit/design_system/brand_assets.dart';
import 'package:gastrogit/design_system/components/icons/gg_icon.dart';
import 'package:gastrogit/design_system/layout/adaptive_scaffold.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/auth/presentation/sign_in_screen.dart';
import 'package:gastrogit/features/auth/presentation/sign_up_screen.dart';
import 'package:gastrogit/features/auth/presentation/welcome_screen.dart';
import 'package:gastrogit/features/explore/presentation/explore_screen.dart';
import 'package:gastrogit/features/legal/presentation/privacy_policy_screen.dart';
import 'package:gastrogit/features/legal/presentation/public_account_deletion_info_screen.dart';
import 'package:gastrogit/features/legal/presentation/terms_of_service_screen.dart';
import 'package:gastrogit/features/moderation/domain/client_policy_model.dart';
import 'package:gastrogit/features/moderation/presentation/blocked_chefs_screen.dart';
import 'package:gastrogit/features/moderation/presentation/client_policy_controller.dart';
import 'package:gastrogit/features/moderation/presentation/force_update_screen.dart';
import 'package:gastrogit/features/profile/presentation/profile_screen.dart';
import 'package:gastrogit/features/profile/presentation/public_chef_profile_screen.dart';
import 'package:gastrogit/features/recipes/presentation/commit_detail_screen.dart';
import 'package:gastrogit/features/recipes/presentation/editor/models/recipe_editor_args.dart';
import 'package:gastrogit/features/recipes/presentation/editor/recipe_editor_screen.dart';
import 'package:gastrogit/features/recipes/presentation/my_recipes_screen.dart';
import 'package:gastrogit/features/recipes/presentation/recipe_detail_screen.dart';
import 'package:gastrogit/features/recipes/presentation/history/recipe_history_screen.dart';
import 'package:gastrogit/features/settings/presentation/delete_account_screen.dart';
import 'package:gastrogit/features/settings/presentation/settings_screen.dart';

part 'app_router.g.dart';

/// Sanitizes redirect destinations to prevent open redirects and auth redirect loops.
String? _sanitizeFromRedirect(String? from) {
  if (from == null || from.isEmpty) return null;
  // Must be an internal relative path and never scheme-relative (e.g. //evil.com)
  if (!from.startsWith('/') || from.startsWith('//')) return null;
  final uri = Uri.tryParse(from);
  if (uri == null) return null;
  final targetPath = uri.path;
  if (targetPath == AppRoutes.welcome ||
      targetPath == AppRoutes.signIn ||
      targetPath == AppRoutes.signUp) {
    return null;
  }
  return from;
}

bool _isEditRecipePath(String path) {
  final segments = path.split('/').where((s) => s.isNotEmpty).toList();
  return segments.length == 3 &&
      segments[2] == 'edit' &&
      !AppRoutes.isReservedHandle(segments[0]);
}

/// Provides the centralized application [GoRouter] instance configured with responsive shell,
/// deep links, auth state redirects, and reserved handle validations (ADR-014, ADR-018).
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final navigatorKey = GlobalKey<NavigatorState>(debugLabel: 'appRouterNav');
  final refreshNotifier = RouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  final router = GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: AppRoutes.explore,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final policyState = ref.read(clientPolicyControllerProvider).valueOrNull;
      final path = state.uri.path;

      if (policyState is ClientUpdateRequired) {
        if (path != AppRoutes.forceUpdate) {
          return AppRoutes.forceUpdate;
        }
        return null;
      }
      if (path == AppRoutes.forceUpdate) {
        return AppRoutes.explore;
      }

      final authState = ref.read(authControllerProvider);

      // Root redirects to /explore
      if (path == AppRoutes.root || path.isEmpty) {
        return AppRoutes.explore;
      }

      // Guest entry screens (welcome, sign-in, sign-up) redirect authenticated users to destination or /explore
      if (authState.isAuthenticated) {
        if (path == AppRoutes.welcome ||
            path == AppRoutes.signIn ||
            path == AppRoutes.signUp) {
          final sanitizedFrom = _sanitizeFromRedirect(
            state.uri.queryParameters['from'],
          );
          return sanitizedFrom ?? AppRoutes.explore;
        }
      } else {
        // Protected actions (e.g. account deletion, blocked users, creating/editing recipes) redirect unauthenticated sessions to sign-in
        if (path == AppRoutes.deleteAccount ||
            path == AppRoutes.blockedUsers ||
            path == AppRoutes.newRecipe ||
            _isEditRecipePath(path)) {
          return AppRoutes.signInWithFrom(state.uri.toString());
        }
      }

      return null;
    },
    routes: [
      // Static guest entry & auth screens (declared before :owner parameterised routes)
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) =>
            WelcomeScreen(from: state.uri.queryParameters['from']),
      ),
      GoRoute(
        path: AppRoutes.signIn,
        builder: (context, state) =>
            SignInScreen(from: state.uri.queryParameters['from']),
      ),
      GoRoute(
        path: AppRoutes.signUp,
        builder: (context, state) =>
            SignUpScreen(from: state.uri.queryParameters['from']),
      ),
      GoRoute(
        path: AppRoutes.forceUpdate,
        builder: (context, state) => const ForceUpdateScreen(),
      ),
      GoRoute(
        path: AppRoutes.privacy,
        builder: (context, state) => const PrivacyPolicyScreen(),
      ),
      GoRoute(
        path: AppRoutes.terms,
        builder: (context, state) => const TermsOfServiceScreen(),
      ),
      GoRoute(
        path: AppRoutes.accountDeletion,
        builder: (context, state) => const PublicAccountDeletionInfoScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.blockedUsers,
        builder: (context, state) => const BlockedChefsScreen(),
      ),
      GoRoute(
        path: AppRoutes.deleteAccount,
        builder: (context, state) => const DeleteAccountScreen(),
      ),
      GoRoute(
        path: AppRoutes.newRecipe,
        builder: (context, state) =>
            const RecipeEditorScreen(args: RecipeEditorArgs()),
      ),

      // Adaptive responsive shell with 3 indexed branches: Explore, My Recipes, Profile
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          final l10n = context.l10n;
          return AdaptiveScaffold(
            currentIndex: navigationShell.currentIndex,
            onDestinationSelected: (index) {
              navigationShell.goBranch(
                index,
                initialLocation: index == navigationShell.currentIndex,
              );
            },
            bodyWrapper: (context, child) =>
                EnvRibbon(child: OfflineBannerHost(child: child)),
            destinations: [
              AdaptiveScaffoldDestination(
                label: l10n.navExplore,
                icon: const GgIcon(BrandAssets.iconNavExplore),
              ),
              AdaptiveScaffoldDestination(
                label: l10n.navMyRecipes,
                icon: const GgIcon(BrandAssets.iconNavRecipes),
              ),
              AdaptiveScaffoldDestination(
                label: l10n.navProfile,
                icon: const GgIcon(BrandAssets.iconNavProfile),
              ),
            ],
            body: navigationShell,
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.explore,
                builder: (context, state) => const ExploreScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.myRecipes,
                builder: (context, state) => const MyRecipesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),

      // Parameterized deep link routes (commits, branches, history, default branch)
      GoRoute(
        path: AppRoutes.commitPattern,
        builder: (context, state) {
          final owner = state.pathParameters['owner'] ?? '';
          final slug = state.pathParameters['slug'] ?? '';
          final hash = state.pathParameters['hash'] ?? '';

          if (AppRoutes.isReservedHandle(owner) ||
              !AppRoutes.isValidCommitHash(hash)) {
            return NotFoundScreen(path: state.uri.toString());
          }

          return CommitDetailScreen(owner: owner, slug: slug, hash: hash);
        },
      ),
      GoRoute(
        path: AppRoutes.recipeBranchPattern,
        builder: (context, state) {
          final owner = state.pathParameters['owner'] ?? '';
          final slug = state.pathParameters['slug'] ?? '';
          final rawBranch = state.pathParameters['branch'] ?? '';

          if (AppRoutes.isReservedHandle(owner)) {
            return NotFoundScreen(path: state.uri.toString());
          }

          String decodedBranch;
          try {
            decodedBranch = Uri.decodeComponent(rawBranch);
          } catch (_) {
            return NotFoundScreen(path: state.uri.toString());
          }

          return RecipeDetailScreen(
            owner: owner,
            slug: slug,
            branch: decodedBranch,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.historyPattern,
        builder: (context, state) {
          final owner = state.pathParameters['owner'] ?? '';
          final slug = state.pathParameters['slug'] ?? '';
          // Query parameter is already decoded by Uri.queryParameters
          final branch = state.uri.queryParameters['branch'];

          if (AppRoutes.isReservedHandle(owner)) {
            return NotFoundScreen(path: state.uri.toString());
          }

          return RecipeHistoryScreen(owner: owner, slug: slug, branch: branch);
        },
      ),
      GoRoute(
        path: AppRoutes.editRecipePattern,
        builder: (context, state) {
          final owner = state.pathParameters['owner'] ?? '';
          final slug = state.pathParameters['slug'] ?? '';
          final branch = state.uri.queryParameters['branch'];

          if (AppRoutes.isReservedHandle(owner)) {
            return NotFoundScreen(path: state.uri.toString());
          }

          return RecipeEditorScreen(
            args: RecipeEditorArgs(owner: owner, slug: slug, branch: branch),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.userProfilePattern,
        builder: (context, state) {
          final handle = state.pathParameters['handle'] ?? '';
          if (AppRoutes.isReservedHandle(handle)) {
            return NotFoundScreen(path: state.uri.toString());
          }
          return PublicChefProfileScreen(handle: handle);
        },
      ),
      GoRoute(
        path: AppRoutes.recipePattern,
        builder: (context, state) {
          final owner = state.pathParameters['owner'] ?? '';
          final slug = state.pathParameters['slug'] ?? '';

          if (AppRoutes.isReservedHandle(owner)) {
            return NotFoundScreen(path: state.uri.toString());
          }

          return RecipeDetailScreen(owner: owner, slug: slug);
        },
      ),
    ],
    errorBuilder: (context, state) =>
        NotFoundScreen(path: state.uri.toString()),
  );

  ref.onDispose(router.dispose);
  return router;
}
