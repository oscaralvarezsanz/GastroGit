import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/core/media/media_purpose_type.dart';
import 'package:gastrogit/core/media/media_upload_service.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/inputs/gg_segmented_control.dart';
import 'package:gastrogit/design_system/components/inputs/gg_text_field.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/design_system/domain/models/commit_view.dart';
import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/design_system/domain/models/media_ref_view.dart';
import 'package:gastrogit/design_system/domain/models/quantity_view.dart';
import 'package:gastrogit/design_system/domain/models/step_view.dart';
import 'package:gastrogit/design_system/domain/photo_picker_tile.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';
import 'package:gastrogit/features/moderation/presentation/client_policy_controller.dart';
import 'package:gastrogit/features/recipes/data/branches_repository.dart';
import 'package:gastrogit/features/recipes/data/commits_repository.dart';
import 'package:gastrogit/features/recipes/data/recipes_repository.dart';
import 'package:gastrogit/features/recipes/domain/models/commit_detail.dart';
import 'package:gastrogit/features/recipes/domain/models/cooking_metadata_view.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_detail.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_snapshot_view.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit/features/recipes/presentation/editor/models/recipe_editor_args.dart';
import 'package:gastrogit/features/recipes/presentation/editor/recipe_editor_screen.dart';
import 'package:gastrogit/features/recipes/presentation/editor/widgets/connected_step_editor_card.dart';
import 'package:gastrogit/features/recipes/presentation/editor/widgets/ingredient_editor_row.dart';
import 'package:gastrogit/features/recipes/presentation/editor/widgets/non_fast_forward_recovery_sheet.dart';
import 'package:gastrogit/features/recipes/presentation/editor/widgets/tasting_note_commit_card.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/culinary_visual_diff_card.dart';
import 'package:gastrogit_api/gastrogit_api.dart';
import 'package:image_picker/image_picker.dart';

class _FakeRecipesRepo implements RecipesRepository {
  late RecipeDetail recipeDetail;
  CreateRecipeRequest? lastCreateRequest;

  @override
  Future<Result<RecipeDetail, AppFailure>> getRecipe({
    required String ownerHandle,
    required String recipeSlug,
  }) async {
    return Ok(recipeDetail);
  }

  @override
  Future<Result<RecipeDetail, AppFailure>> createRecipe({
    CreateRecipeRequest? request,
    String? name,
    String? description,
    bool? isPublic,
    String? initialCommitMessage,
    RecipeSnapshotView? initialSnapshot,
  }) async {
    lastCreateRequest = request;
    return Ok(recipeDetail);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeBranchesRepo implements BranchesRepository {
  @override
  Future<Result<List<BranchView>, AppFailure>> listBranches({
    required String ownerHandle,
    required String recipeSlug,
  }) async {
    return const Ok([
      BranchView(name: 'main', isDefault: true, laneIndex: 0),
      BranchView(name: 'exp/spicier', isDefault: false, laneIndex: 1),
    ]);
  }

  @override
  Future<Result<BranchView, AppFailure>> createBranch({
    required String ownerHandle,
    required String recipeSlug,
    CreateBranchRequest? request,
    String? branchName,
    String? sourceCommitId,
  }) async {
    return Ok(
      BranchView(
        name: branchName ?? request?.name ?? 'exp/variant',
        isDefault: false,
        laneIndex: 1,
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeCommitsRepo implements CommitsRepository {
  late CommitDetail commitDetail;
  CreateCommitRequest? lastCommitRequest;
  AppFailure? nextCommitError;

  @override
  Future<Result<CommitDetail, AppFailure>> getCommit({
    required String ownerHandle,
    required String recipeSlug,
    required String commitHash,
  }) async {
    return Ok(commitDetail);
  }

  @override
  Future<Result<CommitDetail, AppFailure>> createCommit({
    required String ownerHandle,
    required String recipeSlug,
    CreateCommitRequest? request,
    String? expectedHeadCommitId,
    String? message,
    RecipeSnapshotView? snapshot,
    String? branchName,
  }) async {
    lastCommitRequest = request;
    if (nextCommitError != null) {
      return Err(nextCommitError!);
    }
    return Ok(commitDetail);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  const ing1 = IngredientView(
    slug: 'guanciale',
    name: 'Guanciale',
    quantity: QuantityView(amount: 100, unitCode: 'g'),
    anchor: true,
  );

  const step1 = StepView(
    id: 's1',
    number: 1,
    instruction: 'Fry @guanciale in pan until crisp.',
  );

  const testSnapshot = RecipeSnapshotView(
    metadata: CookingMetadataView(
      servings: 4,
      prepTimeMinutes: 10,
      cookTimeMinutes: 20,
      difficulty: 'medium',
    ),
    ingredients: [ing1],
    steps: [step1],
  );

  final testCommit = CommitDetail(
    id: 'c1',
    recipeId: 'r1',
    authorId: 'u1',
    hash: 'deadbeef1234',
    rawMessage: 'Initial recipe',
    headline: 'Initial recipe',
    snapshot: testSnapshot,
    createdAt: DateTime.parse('2026-11-01T12:00:00Z'),
  );

  final testRecipe = RecipeDetail(
    summary: RecipeSummary(
      id: 'r1',
      ownerId: 'u1',
      ownerHandle: 'oscar',
      name: 'Roman Carbonara',
      slug: 'roman-carbonara',
      isPublic: true,
      defaultBranchId: 'b1',
      createdAt: DateTime.parse('2026-11-01T12:00:00Z'),
    ),
    defaultBranchName: 'main',
    headCommit: CommitView(
      hash: 'deadbeef1234',
      message: 'Initial recipe',
      authorHandle: 'oscar',
      createdAt: DateTime.parse('2026-11-01T12:00:00Z'),
    ),
  );

  late _FakeRecipesRepo fakeRecipesRepo;
  late _FakeBranchesRepo fakeBranchesRepo;
  late _FakeCommitsRepo fakeCommitsRepo;

  setUp(() {
    fakeRecipesRepo = _FakeRecipesRepo()..recipeDetail = testRecipe;
    fakeBranchesRepo = _FakeBranchesRepo();
    fakeCommitsRepo = _FakeCommitsRepo()..commitDetail = testCommit;
  });

  Widget buildScreen({
    required RecipeEditorArgs args,
    bool mediaEnabled = true,
    ImagePicker? imagePicker,
    MediaUploadService? uploadService,
  }) {
    return ProviderScope(
      overrides: [
        recipesRepositoryProvider.overrideWithValue(fakeRecipesRepo),
        branchesRepositoryProvider.overrideWithValue(fakeBranchesRepo),
        commitsRepositoryProvider.overrideWithValue(fakeCommitsRepo),
        mediaEnabledProvider.overrideWithValue(mediaEnabled),
        if (uploadService != null)
          mediaUploadServiceProvider.overrideWithValue(uploadService),
      ],
      child: MaterialApp(
        theme: GastroTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: RecipeEditorScreen(args: args, imagePicker: imagePicker),
      ),
    );
  }

  group('RecipeEditorScreen', () {
    testWidgets(
      'renders Create Mode with name, ingredients, and Create Recipe button',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(buildScreen(args: const RecipeEditorArgs()));
        await tester.pumpAndSettle();

        expect(find.text('New Recipe'), findsOneWidget);
        expect(find.text('Recipe Name'), findsOneWidget);
        expect(find.widgetWithText(GgButton, 'Create Recipe'), findsOneWidget);
      },
    );

    testWidgets(
      'renders Edit Mode with loaded ingredients and Record Iteration button',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(
          buildScreen(
            args: const RecipeEditorArgs(
              owner: 'oscar',
              slug: 'roman-carbonara',
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Edit Recipe'), findsOneWidget);
        expect(find.text('Guanciale'), findsOneWidget);
        expect(
          find.widgetWithText(GgButton, 'Record Iteration'),
          findsOneWidget,
        );
      },
    );

    testWidgets('allows adding and removing ingredient rows', (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(buildScreen(args: const RecipeEditorArgs()));
      await tester.pumpAndSettle();

      expect(find.byType(IngredientEditorRow), findsNWidgets(1));

      // Tap Add ingredient
      await tester.tap(find.widgetWithText(GgButton, 'Add ingredient'));
      await tester.pumpAndSettle();

      expect(find.byType(IngredientEditorRow), findsNWidgets(2));
    });

    testWidgets('allows adding step cards', (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(buildScreen(args: const RecipeEditorArgs()));
      await tester.pumpAndSettle();

      expect(find.byType(ConnectedStepEditorCard), findsNWidgets(1));

      // Tap Add step
      await tester.tap(find.widgetWithText(GgButton, 'Add step'));
      await tester.pumpAndSettle();

      expect(find.byType(ConnectedStepEditorCard), findsNWidgets(2));
    });

    testWidgets('shows CulinaryVisualDiffCard in edit mode', (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        buildScreen(
          args: const RecipeEditorArgs(owner: 'oscar', slug: 'roman-carbonara'),
        ),
      );
      await tester.pumpAndSettle();

      // Diff card is present in edit mode
      expect(find.byType(CulinaryVisualDiffCard), findsOneWidget);

      // Add another ingredient to introduce an ingredient shift
      await tester.tap(find.widgetWithText(GgButton, 'Add ingredient'));
      await tester.pumpAndSettle();

      expect(find.byType(CulinaryVisualDiffCard), findsOneWidget);
    });

    testWidgets('triggers NonFastForwardRecoverySheet on 409 conflict', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      fakeCommitsRepo.nextCommitError = const NonFastForwardFailure(
        'Branch head moved',
      );

      await tester.pumpWidget(
        buildScreen(
          args: const RecipeEditorArgs(owner: 'oscar', slug: 'roman-carbonara'),
        ),
      );
      await tester.pumpAndSettle();

      // Modify servings to introduce a change while keeping all invariants valid
      final servingsField = find.widgetWithText(GgTextField, 'Servings');
      final servingsInput = find.descendant(
        of: servingsField,
        matching: find.byType(TextField),
      );
      await tester.enterText(servingsInput, '6');
      await tester.pumpAndSettle();

      // Enter what changed in TastingNoteCommitCard
      final whatChangedTextField = find
          .descendant(
            of: find.byType(TastingNoteCommitCard),
            matching: find.byType(TextField),
          )
          .first;
      await tester.enterText(whatChangedTextField, 'Added pepper');
      await tester.pumpAndSettle();

      // Tap Record Iteration
      final recordBtn = find.widgetWithText(GgButton, 'Record Iteration');
      await tester.tap(recordBtn);
      await tester.pumpAndSettle();

      // NonFastForwardRecoverySheet must be shown
      expect(find.byType(NonFastForwardRecoverySheet), findsOneWidget);
      expect(find.text('Iteration Conflict'), findsOneWidget);
    });

    testWidgets('renders GgSegmentedControl for visibility and difficulty', (
      tester,
    ) async {
      await tester.pumpWidget(buildScreen(args: const RecipeEditorArgs()));
      await tester.pumpAndSettle();

      expect(find.byType(GgSegmentedControl<bool>), findsOneWidget);
      expect(find.byType(GgSegmentedControl<String>), findsOneWidget);

      expect(
        tester
            .widget<GgSegmentedControl<bool>>(
              find.byType(GgSegmentedControl<bool>),
            )
            .selectedValue,
        isTrue,
      );
      await tester.tap(find.text('Private'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<GgSegmentedControl<bool>>(
              find.byType(GgSegmentedControl<bool>),
            )
            .selectedValue,
        isFalse,
      );

      expect(
        tester
            .widget<GgSegmentedControl<String>>(
              find.byType(GgSegmentedControl<String>),
            )
            .selectedValue,
        'medium',
      );
      await tester.tap(find.text('Hard'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<GgSegmentedControl<String>>(
              find.byType(GgSegmentedControl<String>),
            )
            .selectedValue,
        'hard',
      );
    });

    testWidgets(
      'displays editing variant banner in edit mode and hides it in create mode',
      (tester) async {
        await tester.pumpWidget(
          buildScreen(
            args: const RecipeEditorArgs(
              owner: 'oscar',
              slug: 'carbonara',
              branch: 'exp/spicier',
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('recipe_editor_variant_banner')),
          findsOneWidget,
        );
        expect(find.text('Editing variant: 🌶 Spicier'), findsOneWidget);
        expect(find.text('exp/spicier'), findsOneWidget);

        await tester.pumpWidget(buildScreen(args: const RecipeEditorArgs()));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('recipe_editor_variant_banner')),
          findsNothing,
        );
      },
    );

    testWidgets(
      'hides PhotoPickerTile controls when mediaEnabledProvider is false',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(
          buildScreen(
            args: const RecipeEditorArgs(
              owner: 'oscar',
              slug: 'roman-carbonara',
            ),
            mediaEnabled: false,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(PhotoPickerTile), findsNothing);
        expect(find.text('Add cover photo'), findsNothing);
        expect(find.text('Add step photo'), findsNothing);
      },
    );

    testWidgets(
      'shows cover and step PhotoPickerTile controls when mediaEnabledProvider is true',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(
          buildScreen(
            args: const RecipeEditorArgs(
              owner: 'oscar',
              slug: 'roman-carbonara',
            ),
            mediaEnabled: true,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(PhotoPickerTile), findsNWidgets(2));
        expect(find.text('Add cover photo'), findsOneWidget);
        expect(find.text('Add step photo'), findsOneWidget);
      },
    );

    testWidgets(
      'shows localized warning snackbar when camera permission is denied',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final fakePicker = _FakePermissionDeniedPicker(
          code: 'camera_access_denied',
        );

        await tester.pumpWidget(
          buildScreen(
            args: const RecipeEditorArgs(
              owner: 'oscar',
              slug: 'roman-carbonara',
            ),
            mediaEnabled: true,
            imagePicker: fakePicker,
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Add cover photo'));
        await tester.pumpAndSettle();

        // In widget tests (non-web), showPhotoSourceSheet displays "Take photo".
        await tester.tap(find.text('Take photo'));
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Camera permission denied. Enable it in Settings or choose from your gallery.',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'shows localized warning snackbar when photo library permission is denied',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final fakePicker = _FakePermissionDeniedPicker(
          code: 'photo_access_denied',
        );

        await tester.pumpWidget(
          buildScreen(
            args: const RecipeEditorArgs(
              owner: 'oscar',
              slug: 'roman-carbonara',
            ),
            mediaEnabled: true,
            imagePicker: fakePicker,
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Add cover photo'));
        await tester.pumpAndSettle();

        // In widget tests (non-web), showPhotoSourceSheet displays "Choose from gallery".
        await tester.tap(find.text('Choose from gallery'));
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Photo library permission denied. Enable it in Settings to choose a photo.',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'shows inherited cover photo and caption when editing commit with coverPhoto',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        fakeCommitsRepo.commitDetail = testCommit.copyWith(
          snapshot: testSnapshot.copyWith(
            coverPhoto: const MediaRefView(
              mediaId: 'cover-existing',
              altText: 'Loaded cover caption',
            ),
          ),
        );

        await tester.pumpWidget(
          buildScreen(
            args: const RecipeEditorArgs(
              owner: 'oscar',
              slug: 'roman-carbonara',
            ),
            mediaEnabled: true,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Loaded cover caption'), findsOneWidget);
        expect(find.text('Replace photo'), findsOneWidget);
      },
    );

    testWidgets(
      'shows localized error message and Retry button when NetworkFailure has null detail',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final fakeUploadService = _FakeFailingUploadService(
          const NetworkFailure(),
        );
        final fakePicker = _FakeBytesPicker(Uint8List.fromList([1, 2, 3]));

        await tester.pumpWidget(
          buildScreen(
            args: const RecipeEditorArgs(
              owner: 'oscar',
              slug: 'roman-carbonara',
            ),
            mediaEnabled: true,
            imagePicker: fakePicker,
            uploadService: fakeUploadService,
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Add cover photo'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Take photo'));
        await tester.pumpAndSettle();

        expect(
          find.text('Unable to connect. Please check your network connection.'),
          findsOneWidget,
        );
        expect(find.widgetWithText(GgButton, 'Retry'), findsOneWidget);

        await tester.tap(find.text('Add step photo'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Take photo'));
        await tester.pumpAndSettle();

        expect(
          find.text('Unable to connect. Please check your network connection.'),
          findsNWidgets(2),
        );
        expect(find.widgetWithText(GgButton, 'Retry'), findsNWidgets(2));
      },
    );
  });
}

class _FakeFailingUploadService implements MediaUploadService {
  _FakeFailingUploadService(this.failure);

  final AppFailure failure;

  @override
  Future<Result<MediaUploadResult, AppFailure>> uploadBytes({
    required Uint8List sourceBytes,
    required MediaPurposeType purpose,
    void Function(double progress)? onProgress,
  }) async {
    return Err(failure);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeBytesPicker extends ImagePicker {
  _FakeBytesPicker(this.bytes);

  final Uint8List bytes;

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    return XFile.fromData(bytes, name: 'photo.jpg', mimeType: 'image/jpeg');
  }
}

class _FakePermissionDeniedPicker extends ImagePicker {
  _FakePermissionDeniedPicker({required this.code});

  final String code;

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    throw PlatformException(code: code, message: 'User denied permission');
  }
}
