import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/core/media/media_purpose_type.dart';
import 'package:gastrogit/core/media/media_upload_service.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/core/routing/app_routes.dart';
import 'package:gastrogit/design_system/components/containers/gg_avatar.dart';
import 'package:gastrogit/design_system/components/states/gg_empty_state.dart';
import 'package:gastrogit/design_system/domain/models/media_ref_view.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/auth/presentation/widgets/guest_prompt_view.dart';
import 'package:gastrogit/features/moderation/presentation/client_policy_controller.dart';
import 'package:gastrogit/features/profile/data/profile_repository.dart';
import 'package:gastrogit/features/profile/domain/chef_profile.dart';
import 'package:gastrogit/features/profile/presentation/profile_screen.dart';
import 'package:gastrogit/features/profile/presentation/widgets/chef_profile_header.dart';
import 'package:gastrogit/features/recipes/domain/models/cursor_page.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/recipe_card.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';

class _MockMediaUploadService extends Mock implements MediaUploadService {}

class _FakeImagePicker extends ImagePicker {
  _FakeImagePicker({this.bytes, this.errorCode});
  final Uint8List? bytes;
  final String? errorCode;

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    if (errorCode != null) {
      throw PlatformException(code: errorCode!, message: 'Permission denied');
    }
    if (bytes == null) return null;
    return XFile.fromData(bytes!, name: 'avatar.jpg', mimeType: 'image/jpeg');
  }
}

class _FakeAuthController extends AuthController {
  _FakeAuthController(this._initialState);
  final AuthState _initialState;

  @override
  AuthState build() => _initialState;
}

class _FakeProfileRepository implements ProfileRepository {
  _FakeProfileRepository({this.profile, this.recipes = const []});
  final ChefProfile? profile;
  final List<RecipeSummary> recipes;
  String? updatedAvatarMediaId;
  int removeAvatarCalls = 0;

  @override
  Future<Result<ChefProfile, AppFailure>> getMyProfile() async {
    return Ok(
      profile ??
          ChefProfile(
            id: 'u1',
            handle: 'oscar',
            displayName: 'Oscar',
            email: 'oscar@gastrogit.com',
            createdAt: DateTime(2026, 1, 1),
          ),
    );
  }

  @override
  Future<Result<ChefProfile, AppFailure>> getPublicProfile(
    String handle,
  ) async {
    return Ok(
      ChefProfile(
        id: 'u1',
        handle: handle,
        displayName: 'Chef $handle',
        createdAt: DateTime(2026, 1, 1),
      ),
    );
  }

  @override
  Future<Result<CursorPage<RecipeSummary>, AppFailure>> listMyRecipes({
    String? cursor,
    int? limit,
  }) async {
    return Ok(CursorPage(items: recipes, nextCursor: null, hasMore: false));
  }

  @override
  Future<Result<CursorPage<RecipeSummary>, AppFailure>> listUserRecipes({
    required String ownerHandle,
    String? cursor,
    int? limit,
  }) async {
    return Ok(CursorPage(items: recipes, nextCursor: null, hasMore: false));
  }

  @override
  Future<Result<ChefProfile, AppFailure>> updateAvatar(String mediaId) async {
    updatedAvatarMediaId = mediaId;
    final base =
        profile ??
        ChefProfile(
          id: 'u1',
          handle: 'oscar',
          displayName: 'Oscar',
          email: 'oscar@gastrogit.com',
          createdAt: DateTime(2026, 1, 1),
        );
    return Ok(base.copyWith(avatar: MediaRefView(mediaId: mediaId, url: null)));
  }

  @override
  Future<Result<void, AppFailure>> removeAvatar() async {
    removeAvatarCalls += 1;
    return const Ok<void, AppFailure>(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _buildProfileScreenApp({
  required AuthState authState,
  ChefProfile? profile,
  List<RecipeSummary> recipes = const [],
  GoRouter? router,
  bool mediaEnabled = false,
  ImagePicker? imagePicker,
  MediaUploadService? mediaUploadService,
  ProfileRepository? profileRepository,
}) {
  final testRouter =
      router ??
      GoRouter(
        initialLocation: AppRoutes.profile,
        routes: [
          GoRoute(
            path: AppRoutes.profile,
            builder: (context, state) =>
                ProfileScreen(imagePicker: imagePicker),
          ),
          GoRoute(
            path: AppRoutes.settings,
            builder: (context, state) =>
                const Scaffold(body: Text('Settings Screen')),
          ),
          GoRoute(
            path: AppRoutes.newRecipe,
            builder: (context, state) =>
                const Scaffold(body: Text('New Recipe Screen')),
          ),
        ],
      );

  return ProviderScope(
    overrides: [
      authControllerProvider.overrideWith(() => _FakeAuthController(authState)),
      mediaEnabledProvider.overrideWithValue(mediaEnabled),
      if (mediaUploadService != null)
        mediaUploadServiceProvider.overrideWithValue(mediaUploadService),
      profileRepositoryProvider.overrideWithValue(
        profileRepository ??
            _FakeProfileRepository(profile: profile, recipes: recipes),
      ),
    ],
    child: MaterialApp.router(
      routerConfig: testRouter,
      theme: GastroTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

void main() {
  final sampleRecipes = [
    RecipeSummary(
      id: 'r1',
      ownerId: 'u1',
      ownerHandle: 'oscar',
      name: 'Carbonara Clásica',
      slug: 'carbonara-clasica',
      description: 'Classic roman pasta',
      isPublic: true,
      createdAt: DateTime(2026, 2, 1),
    ),
    RecipeSummary(
      id: 'r2',
      ownerId: 'u1',
      ownerHandle: 'oscar',
      name: 'Secret Cacio e Pepe',
      slug: 'secret-cacio-e-pepe',
      description: 'Private family recipe',
      isPublic: false,
      createdAt: DateTime(2026, 2, 2),
    ),
  ];

  group('ProfileScreen', () {
    testWidgets(
      'guest sees GuestPromptView and can navigate to Settings via AppBar',
      (tester) async {
        await tester.pumpWidget(
          _buildProfileScreenApp(authState: const AuthState.guest()),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AppBar), findsNothing);
        expect(find.byType(GuestPromptView), findsOneWidget);
        expect(find.text('Your Cook Profile'), findsOneWidget);

        final settingsButton = find.byTooltip('Settings');
        expect(settingsButton, findsOneWidget);

        await tester.tap(settingsButton);
        await tester.pumpAndSettle();

        expect(find.text('Settings Screen'), findsOneWidget);
      },
    );

    testWidgets(
      'authenticated user sees ChefProfileHeader, recipe cards with visibility, and filter chips',
      (tester) async {
        final user = AuthenticatedUser(
          id: 'u1',
          handle: 'oscar',
          displayName: 'Oscar',
          createdAt: DateTime(2026, 1, 1),
        );

        await tester.pumpWidget(
          _buildProfileScreenApp(
            authState: AuthState.authenticated(user: user),
            recipes: sampleRecipes,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ChefProfileHeader), findsOneWidget);
        expect(find.text('Oscar'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(ChefProfileHeader),
            matching: find.text('@oscar'),
          ),
          findsOneWidget,
        );

        expect(find.byType(RecipeCard), findsNWidgets(2));
        expect(find.text('Carbonara Clásica'), findsOneWidget);
        expect(find.text('Secret Cacio e Pepe'), findsOneWidget);

        // Visibility chips
        expect(find.text('All (2)'), findsOneWidget);
        expect(find.text('Public (1)'), findsOneWidget);
        expect(find.text('Private (1)'), findsOneWidget);

        // Filtering
        await tester.tap(find.text('Public (1)'));
        await tester.pumpAndSettle();

        expect(find.text('Carbonara Clásica'), findsOneWidget);
        expect(find.text('Secret Cacio e Pepe'), findsNothing);
      },
    );

    testWidgets(
      'authenticated user with 0 recipes sees empty state with New Recipe action',
      (tester) async {
        final user = AuthenticatedUser(
          id: 'u1',
          handle: 'oscar',
          displayName: 'Oscar',
          createdAt: DateTime(2026, 1, 1),
        );

        await tester.pumpWidget(
          _buildProfileScreenApp(
            authState: AuthState.authenticated(user: user),
            recipes: const [],
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ChefProfileHeader), findsOneWidget);
        expect(find.byType(GgEmptyState), findsOneWidget);
        expect(find.text('No recipes yet'), findsOneWidget);
      },
    );

    testWidgets('hides avatar edit badge when mediaEnabled is false', (
      tester,
    ) async {
      final user = AuthenticatedUser(
        id: 'u1',
        handle: 'oscar',
        displayName: 'Oscar',
        createdAt: DateTime(2026, 1, 1),
      );

      await tester.pumpWidget(
        _buildProfileScreenApp(
          authState: AuthState.authenticated(user: user),
          mediaEnabled: false,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.camera_alt_outlined), findsNothing);
      await tester.tap(find.byType(GgAvatar));
      await tester.pumpAndSettle();
      expect(find.text('Photo options'), findsNothing);
    });

    testWidgets(
      'tapping avatar when mediaEnabled is true uploads photo and updates profile',
      (tester) async {
        final user = AuthenticatedUser(
          id: 'u1',
          handle: 'oscar',
          displayName: 'Oscar',
          createdAt: DateTime(2026, 1, 1),
        );
        final mockUpload = _MockMediaUploadService();
        final repo = _FakeProfileRepository(recipes: sampleRecipes);
        final bytes = Uint8List.fromList([7, 8, 9]);

        when(
          () => mockUpload.uploadBytes(
            sourceBytes: bytes,
            purpose: MediaPurposeType.avatar,
            onProgress: any(named: 'onProgress'),
          ),
        ).thenAnswer(
          (_) async => const Ok(
            MediaUploadResult(mediaId: 'med-up-1', sha256: 'sha256'),
          ),
        );

        await tester.pumpWidget(
          _buildProfileScreenApp(
            authState: AuthState.authenticated(user: user),
            mediaEnabled: true,
            imagePicker: _FakeImagePicker(bytes: bytes),
            mediaUploadService: mockUpload,
            profileRepository: repo,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.camera_alt_outlined), findsOneWidget);
        await tester.tap(
          find.descendant(
            of: find.byType(ChefProfileHeader),
            matching: find.byType(GgAvatar),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Photo options'), findsOneWidget);
        expect(find.text('Remove photo'), findsNothing);

        await tester.tap(find.text('Choose from gallery'));
        await tester.pumpAndSettle();

        expect(repo.updatedAvatarMediaId, 'med-up-1');
        expect(find.text('Profile photo updated'), findsOneWidget);
      },
    );

    testWidgets('tapping avatar with existing photo allows removing it', (
      tester,
    ) async {
      const avatar = MediaRefView(mediaId: 'med-existing');
      final user = AuthenticatedUser(
        id: 'u1',
        handle: 'oscar',
        displayName: 'Oscar',
        avatar: avatar,
        createdAt: DateTime(2026, 1, 1),
      );
      final profile = ChefProfile(
        id: 'u1',
        handle: 'oscar',
        displayName: 'Oscar',
        email: 'oscar@gastrogit.com',
        avatar: avatar,
        createdAt: DateTime(2026, 1, 1),
      );
      final repo = _FakeProfileRepository(profile: profile);

      await tester.pumpWidget(
        _buildProfileScreenApp(
          authState: AuthState.authenticated(user: user),
          mediaEnabled: true,
          profileRepository: repo,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(GgAvatar));
      await tester.pumpAndSettle();

      expect(find.text('Remove photo'), findsOneWidget);
      await tester.tap(find.text('Remove photo'));
      await tester.pumpAndSettle();

      expect(repo.removeAvatarCalls, 1);
      expect(find.text('Profile photo removed'), findsOneWidget);
    });

    testWidgets('shows warning snackbar on camera_access_denied', (
      tester,
    ) async {
      final user = AuthenticatedUser(
        id: 'u1',
        handle: 'oscar',
        displayName: 'Oscar',
        createdAt: DateTime(2026, 1, 1),
      );

      await tester.pumpWidget(
        _buildProfileScreenApp(
          authState: AuthState.authenticated(user: user),
          mediaEnabled: true,
          imagePicker: _FakeImagePicker(errorCode: 'camera_access_denied'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(GgAvatar));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Take photo'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Camera permission denied. Enable it in Settings or choose from your gallery.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('shows warning snackbar on photo_access_denied', (
      tester,
    ) async {
      final user = AuthenticatedUser(
        id: 'u1',
        handle: 'oscar',
        displayName: 'Oscar',
        createdAt: DateTime(2026, 1, 1),
      );

      await tester.pumpWidget(
        _buildProfileScreenApp(
          authState: AuthState.authenticated(user: user),
          mediaEnabled: true,
          imagePicker: _FakeImagePicker(errorCode: 'photo_access_denied'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(GgAvatar));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Choose from gallery'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Photo library permission denied. Enable it in Settings to choose a photo.',
        ),
        findsOneWidget,
      );
    });
  });
}
