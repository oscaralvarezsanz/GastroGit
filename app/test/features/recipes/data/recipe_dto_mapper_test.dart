import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/domain/models/media_ref_view.dart';
import 'package:gastrogit/features/recipes/data/mappers/recipe_dto_mapper.dart';
import 'package:gastrogit_api/gastrogit_api.dart';

void main() {
  group('RecipeDtoMapper (ADR-018 §3)', () {
    final now = DateTime.utc(2026, 10, 31, 12, 0);

    test('maps RecipeSummaryResponse to RecipeSummary domain model', () {
      final summaryResponse = RecipeSummaryResponse(
        id: 'rec-1',
        ownerId: 'usr-1',
        ownerHandle: 'oscar',
        name: 'Roman Carbonara',
        slug: 'roman-carbonara',
        description: 'Traditional carbonara',
        visibility: RecipeVisibility.PUBLIC,
        defaultBranchId: 'br-1',
        createdAt: now,
      );

      final domain = summaryResponse.toDomain();

      expect(domain.id, equals('rec-1'));
      expect(domain.ownerHandle, equals('oscar'));
      expect(domain.name, equals('Roman Carbonara'));
      expect(domain.slug, equals('roman-carbonara'));
      expect(domain.isPublic, isTrue);
      expect(domain.defaultBranchId, equals('br-1'));
      expect(domain.createdAt, equals(now));
    });

    test('maps RecipeDetailResponse to RecipeDetail domain model', () {
      final detailResponse = RecipeDetailResponse(
        id: 'rec-1',
        ownerId: 'usr-1',
        ownerHandle: 'oscar',
        name: 'Roman Carbonara',
        slug: 'roman-carbonara',
        visibility: RecipeVisibility.PUBLIC,
        defaultBranchId: 'br-1',
        defaultBranchName: 'main',
        headCommit: CommitSummaryResponse(
          id: 'c-1',
          recipeId: 'rec-1',
          authorId: 'usr-1',
          commitHash: 'a1b2c3d4e5f6',
          message: 'Initial recipe',
          createdAt: now,
        ),
        createdAt: now,
      );

      final domain = detailResponse.toDomain();

      expect(domain.summary.slug, equals('roman-carbonara'));
      expect(domain.defaultBranchName, equals('main'));
      expect(domain.headCommit.hash, equals('a1b2c3d4e5f6'));
      expect(domain.headCommit.message, equals('Initial recipe'));
      expect(domain.headCommit.authorHandle, equals('oscar'));
      expect(domain.headCommit.isMerge, isFalse);
    });

    test('maps CommitDetailResponse to CommitDetail parsing TastingNote', () {
      final detailResponse = CommitDetailResponse(
        id: 'c-1',
        recipeId: 'rec-1',
        authorId: 'usr-1',
        commitHash: 'deadbeef1234',
        message: 'Increase yolks to 4 — Why: Richer emulsion and texture',
        snapshot: RecipeSnapshot(
          ingredients: [
            RecipeIngredient(
              slug: 'guanciale',
              name: 'Guanciale',
              quantity: Quantity(amount: 150, unit: 'g'),
              optional: false,
              anchor: false,
            ),
          ],
          steps: [
            CookingStep(
              id: 's-1',
              stepNumber: 1,
              instruction: 'Crisp @guanciale',
              durationSeconds: 480,
              temperature: Temperature(degrees: 160, unit: TemperatureUnit.C),
            ),
          ],
          metadata: CookingMetadata(
            servings: 4,
            prepTimeMinutes: 10,
            cookTimeMinutes: 15,
            difficulty: Difficulty.MEDIUM,
            notes: 'Serve immediately',
          ),
        ),
        createdAt: now,
      );

      final domain = detailResponse.toDomain();

      expect(domain.hash, equals('deadbeef1234'));
      expect(domain.headline, equals('Increase yolks to 4'));
      expect(domain.tastingNote, equals('Richer emulsion and texture'));
      expect(domain.snapshot.ingredients.length, equals(1));
      expect(domain.snapshot.ingredients.first.slug, equals('guanciale'));
      expect(domain.snapshot.steps.length, equals(1));
      expect(domain.snapshot.steps.first.durationSeconds, equals(480));
      expect(domain.snapshot.metadata.servings, equals(4));
      expect(domain.snapshot.metadata.difficulty, equals('medium'));
    });

    test('bidirectional snapshot and component conversions', () {
      final originalDto = RecipeSnapshot(
        ingredients: [
          RecipeIngredient(
            slug: 'spaghetti',
            name: 'Spaghetti',
            quantity: Quantity(amount: 320, unit: 'g'),
            preparation: 'dry pasta',
            optional: false,
            anchor: true,
          ),
        ],
        steps: [
          CookingStep(
            id: 's-1',
            stepNumber: 1,
            instruction: 'Boil pasta',
            durationSeconds: 600,
            temperature: Temperature(degrees: 100, unit: TemperatureUnit.C),
          ),
        ],
        metadata: CookingMetadata(
          servings: 4,
          prepTimeMinutes: 5,
          cookTimeMinutes: 10,
          difficulty: Difficulty.EASY,
        ),
      );

      final domain = originalDto.toDomain();
      final roundTrippedDto = domain.toDto();

      expect(
        roundTrippedDto.ingredients.first.slug,
        equals(originalDto.ingredients.first.slug),
      );
      expect(
        roundTrippedDto.ingredients.first.anchor,
        equals(originalDto.ingredients.first.anchor),
      );
      expect(
        roundTrippedDto.steps.first.stepNumber,
        equals(originalDto.steps.first.stepNumber),
      );
      expect(
        roundTrippedDto.metadata.servings,
        equals(originalDto.metadata.servings),
      );
      expect(
        roundTrippedDto.metadata.difficulty,
        equals(originalDto.metadata.difficulty),
      );
    });

    test(
      'maps CommitHistoryResponse with deterministic laneIndex assignment',
      () {
        final historyResponse = CommitHistoryResponse(
          commits: [
            CommitSummaryResponse(
              id: 'c-1',
              recipeId: 'rec-1',
              authorId: 'usr-1',
              commitHash: 'hash1',
              message: 'Commit 1',
              createdAt: now,
            ),
          ],
          branches: [
            BranchResponse(
              id: 'b-1',
              recipeId: 'rec-1',
              name: 'main',
              headCommitId: 'c-1',
              createdAt: now,
            ),
            BranchResponse(
              id: 'b-2',
              recipeId: 'rec-1',
              name: 'exp/spicy',
              headCommitId: 'c-1',
              createdAt: now,
            ),
            BranchResponse(
              id: 'b-3',
              recipeId: 'rec-1',
              name: 'exp/creamy',
              headCommitId: 'c-1',
              createdAt: now,
            ),
          ],
          hasMore: false,
        );

        final domain = historyResponse.toDomain();

        expect(domain.commits.length, equals(1));
        expect(domain.branches.length, equals(3));

        final mainBranch = domain.branches.firstWhere((b) => b.name == 'main');
        expect(mainBranch.isDefault, isTrue);
        expect(mainBranch.laneIndex, equals(0));

        final spicyBranch = domain.branches.firstWhere(
          (b) => b.name == 'exp/spicy',
        );
        expect(spicyBranch.laneIndex, equals(1));

        final creamyBranch = domain.branches.firstWhere(
          (b) => b.name == 'exp/creamy',
        );
        expect(creamyBranch.laneIndex, equals(2));
      },
    );

    test('maps MediaRef fields on summary, detail, snapshot, and steps', () {
      final expiresAt = DateTime.utc(2026, 11, 1, 0, 0);
      final coverDto = MediaRef(
        mediaId: 'med-cover',
        sha256: 'abc123',
        width: 1200,
        height: 800,
        altText: 'Finished carbonara',
        url: 'https://cdn.example.com/cover.webp?sig=1',
        expiresAt: expiresAt,
      );
      final avatarDto = MediaRef(
        mediaId: 'med-avatar',
        sha256: 'def456',
        width: 256,
        height: 256,
        altText: 'Chef Oscar',
        url: 'https://cdn.example.com/avatar.webp?sig=2',
        expiresAt: expiresAt,
      );
      final stepPhotoDto = MediaRef(
        mediaId: 'med-step-1',
        sha256: 'ghi789',
        width: 800,
        height: 600,
        altText: 'Crisped guanciale',
        url: 'https://cdn.example.com/step1.webp?sig=3',
        expiresAt: expiresAt,
      );

      final summary = RecipeSummaryResponse(
        id: 'rec-1',
        ownerId: 'usr-1',
        ownerHandle: 'oscar',
        ownerAvatar: avatarDto,
        name: 'Roman Carbonara',
        slug: 'roman-carbonara',
        visibility: RecipeVisibility.PUBLIC,
        defaultBranchId: 'br-1',
        coverPhoto: coverDto,
        createdAt: now,
      ).toDomain();

      expect(summary.coverPhoto, equals(coverDto.toDomain()));
      expect(summary.ownerAvatar, equals(avatarDto.toDomain()));
      expect(summary.coverPhoto?.url, equals(coverDto.url));
      expect(summary.coverPhoto?.expiresAt, equals(expiresAt));

      final detail = RecipeDetailResponse(
        id: 'rec-1',
        ownerId: 'usr-1',
        ownerHandle: 'oscar',
        ownerAvatar: avatarDto,
        name: 'Roman Carbonara',
        slug: 'roman-carbonara',
        visibility: RecipeVisibility.PUBLIC,
        defaultBranchId: 'br-1',
        defaultBranchName: 'main',
        headCommit: CommitSummaryResponse(
          id: 'c-1',
          recipeId: 'rec-1',
          authorId: 'usr-1',
          commitHash: 'a1b2c3d4e5f6',
          message: 'Initial recipe',
          createdAt: now,
        ),
        coverPhoto: coverDto,
        createdAt: now,
      ).toDomain();

      expect(detail.summary.coverPhoto, equals(coverDto.toDomain()));
      expect(detail.summary.ownerAvatar, equals(avatarDto.toDomain()));

      final snapshot = RecipeSnapshot(
        ingredients: [
          RecipeIngredient(
            slug: 'guanciale',
            name: 'Guanciale',
            quantity: Quantity(amount: 150, unit: 'g'),
          ),
        ],
        steps: [
          CookingStep(
            id: 's-1',
            stepNumber: 1,
            instruction: 'Crisp guanciale',
            photo: stepPhotoDto,
          ),
        ],
        metadata: CookingMetadata(
          servings: 4,
          prepTimeMinutes: 10,
          cookTimeMinutes: 15,
          difficulty: Difficulty.MEDIUM,
        ),
        coverPhoto: coverDto,
      ).toDomain();

      expect(snapshot.coverPhoto, equals(coverDto.toDomain()));
      expect(snapshot.steps.first.photo, equals(stepPhotoDto.toDomain()));
    });

    test(
      'MediaRefView.toDto strips backend-authoritative fields and trims altText',
      () {
        final expiresAt = DateTime.utc(2026, 11, 1, 0, 0);
        final coverView = MediaRefView(
          mediaId: 'med-cover',
          sha256: 'client-forged-hash',
          width: 9999,
          height: 9999,
          altText: '  Finished carbonara  ',
          url: 'https://evil.example.com/spoof.webp',
          expiresAt: expiresAt,
        );
        final blankAltView = MediaRefView(
          mediaId: 'med-step-1',
          sha256: 'forged',
          width: 100,
          height: 100,
          altText: '   ',
          url: 'https://evil.example.com/step.webp',
          expiresAt: expiresAt,
        );

        final coverDto = coverView.toDto();
        expect(coverDto.mediaId, equals('med-cover'));
        expect(coverDto.altText, equals('Finished carbonara'));
        expect(coverDto.sha256, isNull);
        expect(coverDto.width, isNull);
        expect(coverDto.height, isNull);
        expect(coverDto.url, isNull);
        expect(coverDto.expiresAt, isNull);

        final blankAltDto = blankAltView.toDto();
        expect(blankAltDto.mediaId, equals('med-step-1'));
        expect(blankAltDto.altText, isNull);
        expect(blankAltDto.sha256, isNull);
        expect(blankAltDto.width, isNull);
        expect(blankAltDto.height, isNull);
        expect(blankAltDto.url, isNull);
        expect(blankAltDto.expiresAt, isNull);
      },
    );

    test(
      'RecipeSnapshotView.toDto converts cover and step photos without forged metadata',
      () {
        final expiresAt = DateTime.utc(2026, 11, 1, 0, 0);
        final snapshotDto = RecipeSnapshot(
          ingredients: [
            RecipeIngredient(
              slug: 'spaghetti',
              name: 'Spaghetti',
              quantity: Quantity(amount: 320, unit: 'g'),
            ),
          ],
          steps: [
            CookingStep(
              id: 's-1',
              stepNumber: 1,
              instruction: 'Boil pasta',
              photo: MediaRef(
                mediaId: 'med-step-1',
                sha256: 'abc',
                width: 800,
                height: 600,
                altText: '  Boiling water  ',
                url: 'https://cdn.example.com/step1.webp',
                expiresAt: expiresAt,
              ),
            ),
          ],
          metadata: CookingMetadata(
            servings: 4,
            prepTimeMinutes: 5,
            cookTimeMinutes: 10,
            difficulty: Difficulty.EASY,
          ),
          coverPhoto: MediaRef(
            mediaId: 'med-cover',
            sha256: 'def',
            width: 1200,
            height: 800,
            altText: '  Plated dish  ',
            url: 'https://cdn.example.com/cover.webp',
            expiresAt: expiresAt,
          ),
        );

        final roundTripped = snapshotDto.toDomain().toDto();

        expect(roundTripped.coverPhoto?.mediaId, equals('med-cover'));
        expect(roundTripped.coverPhoto?.altText, equals('Plated dish'));
        expect(roundTripped.coverPhoto?.sha256, isNull);
        expect(roundTripped.coverPhoto?.width, isNull);
        expect(roundTripped.coverPhoto?.height, isNull);
        expect(roundTripped.coverPhoto?.url, isNull);
        expect(roundTripped.coverPhoto?.expiresAt, isNull);

        expect(roundTripped.steps.first.photo?.mediaId, equals('med-step-1'));
        expect(
          roundTripped.steps.first.photo?.altText,
          equals('Boiling water'),
        );
        expect(roundTripped.steps.first.photo?.sha256, isNull);
        expect(roundTripped.steps.first.photo?.width, isNull);
        expect(roundTripped.steps.first.photo?.height, isNull);
        expect(roundTripped.steps.first.photo?.url, isNull);
        expect(roundTripped.steps.first.photo?.expiresAt, isNull);
      },
    );
  });
}
