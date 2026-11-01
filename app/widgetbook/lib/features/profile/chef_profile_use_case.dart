import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/profile/data/profile_repository.dart';
import 'package:gastrogit/features/profile/domain/chef_profile.dart';
import 'package:gastrogit/features/profile/presentation/profile_screen.dart';
import 'package:gastrogit/features/profile/presentation/public_chef_profile_screen.dart';
import 'package:gastrogit/features/profile/presentation/widgets/chef_profile_header.dart';
import 'package:gastrogit/features/recipes/data/recipes_repository.dart';
import 'package:gastrogit/features/recipes/domain/models/cursor_page.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

final _sampleChefProfile = ChefProfile(
  id: 'u-wb-1',
  handle: 'oscar',
  displayName: 'Oscar',
  email: 'oscar@gastrogit.com',
  createdAt: DateTime.now().subtract(const Duration(days: 120)),
);

final _sampleChefRecipes = [
  RecipeSummary(
    id: 'r-wb-1',
    ownerId: 'u-wb-1',
    ownerHandle: 'oscar',
    name: 'Carbonara Clásica',
    slug: 'carbonara-clasica',
    description: 'Auténtica carbonara romana con guanciale y pecorino romano.',
    isPublic: true,
    createdAt: DateTime.now().subtract(const Duration(days: 30)),
  ),
  RecipeSummary(
    id: 'r-wb-2',
    ownerId: 'u-wb-1',
    ownerHandle: 'oscar',
    name: 'Cacio e Pepe Secreto',
    slug: 'cacio-e-pepe-secreto',
    description: 'Técnica perfeccionada durante años.',
    isPublic: false,
    createdAt: DateTime.now().subtract(const Duration(days: 10)),
  ),
];

class _WbAuthController extends AuthController {
  _WbAuthController(this._initialState);
  final AuthState _initialState;

  @override
  AuthState build() => _initialState;
}

class _WbProfileRepository implements ProfileRepository {
  @override
  Future<Result<ChefProfile, AppFailure>> getMyProfile() async =>
      Ok(_sampleChefProfile);

  @override
  Future<Result<ChefProfile, AppFailure>> getPublicProfile(
    String handle,
  ) async => Ok(
    _sampleChefProfile.copyWith(handle: handle, displayName: 'Chef $handle'),
  );

  @override
  Future<Result<CursorPage<RecipeSummary>, AppFailure>> listMyRecipes({
    String? cursor,
    int? limit,
  }) async {
    return Ok(
      CursorPage(items: _sampleChefRecipes, nextCursor: null, hasMore: false),
    );
  }

  @override
  Future<Result<CursorPage<RecipeSummary>, AppFailure>> listUserRecipes({
    required String ownerHandle,
    String? cursor,
    int? limit,
  }) async {
    return Ok(
      CursorPage(
        items: _sampleChefRecipes.where((r) => r.isPublic).toList(),
        nextCursor: null,
        hasMore: false,
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _WbRecipesRepository implements RecipesRepository {
  @override
  Future<Result<CursorPage<RecipeSummary>, AppFailure>> listMyRecipes({
    String? cursor,
    int? limit,
  }) async {
    return Ok(
      CursorPage(items: _sampleChefRecipes, nextCursor: null, hasMore: false),
    );
  }

  @override
  Future<Result<CursorPage<RecipeSummary>, AppFailure>> listUserRecipes({
    required String ownerHandle,
    String? cursor,
    int? limit,
  }) async {
    return Ok(
      CursorPage(
        items: _sampleChefRecipes.where((r) => r.isPublic).toList(),
        nextCursor: null,
        hasMore: false,
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

@widgetbook.UseCase(
  name: 'ChefProfileHeader',
  type: ChefProfileHeader,
  path: '[Features]/Profile',
)
Widget chefProfileHeaderUseCase(BuildContext context) {
  final isOwn = context.knobs.boolean(label: 'Own Profile', initialValue: true);

  return Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 600),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ChefProfileHeader(
          profile: _sampleChefProfile,
          isOwnProfile: isOwn,
        ),
      ),
    ),
  );
}

@widgetbook.UseCase(
  name: 'ProfileScreen',
  type: ProfileScreen,
  path: '[Features]/Profile',
)
Widget profileScreenUseCase(BuildContext context) {
  final isGuest = context.knobs.boolean(
    label: 'Guest Mode',
    initialValue: false,
  );

  final authState = isGuest
      ? const AuthState.guest()
      : AuthState.authenticated(
          user: AuthenticatedUser(
            id: 'u-wb-1',
            handle: 'oscar',
            displayName: 'Oscar',
            createdAt: DateTime.now().subtract(const Duration(days: 120)),
          ),
        );

  return ProviderScope(
    overrides: [
      authControllerProvider.overrideWith(() => _WbAuthController(authState)),
      profileRepositoryProvider.overrideWithValue(_WbProfileRepository()),
      recipesRepositoryProvider.overrideWithValue(_WbRecipesRepository()),
    ],
    child: const ProfileScreen(),
  );
}

@widgetbook.UseCase(
  name: 'PublicChefProfileScreen',
  type: PublicChefProfileScreen,
  path: '[Features]/Profile',
)
Widget publicChefProfileScreenUseCase(BuildContext context) {
  final handle = context.knobs.string(
    label: 'Chef Handle',
    initialValue: 'oscar',
  );

  return ProviderScope(
    overrides: [
      profileRepositoryProvider.overrideWithValue(_WbProfileRepository()),
      recipesRepositoryProvider.overrideWithValue(_WbRecipesRepository()),
    ],
    child: PublicChefProfileScreen(handle: handle),
  );
}
