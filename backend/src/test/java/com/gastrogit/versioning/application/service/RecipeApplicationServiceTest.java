package com.gastrogit.versioning.application.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.gastrogit.identity.application.port.in.GetUserProfilePort;
import com.gastrogit.identity.domain.exception.UserNotFoundException;
import com.gastrogit.identity.domain.model.User;
import com.gastrogit.identity.domain.model.UserHandle;
import com.gastrogit.kitchen.domain.model.CookingMetadata;
import com.gastrogit.kitchen.domain.model.CookingStep;
import com.gastrogit.kitchen.domain.model.Difficulty;
import com.gastrogit.kitchen.domain.model.IngredientSlug;
import com.gastrogit.kitchen.domain.model.MediaRef;
import com.gastrogit.kitchen.domain.model.Quantity;
import com.gastrogit.kitchen.domain.model.RecipeIngredient;
import com.gastrogit.kitchen.domain.model.RecipeSnapshot;
import com.gastrogit.kitchen.domain.model.StepId;
import com.gastrogit.kitchen.domain.model.Unit;
import com.gastrogit.media.application.port.in.ManageMediaLifecyclePort;
import com.gastrogit.media.application.port.in.ResolveMediaUrlPort;
import com.gastrogit.media.domain.exception.MediaAccessDeniedException;
import com.gastrogit.media.domain.model.CacheVisibility;
import com.gastrogit.media.domain.model.SignedMediaUrl;
import com.gastrogit.media.domain.model.ValidatedMediaMetadata;
import com.gastrogit.versioning.application.port.in.CreateRecipePort.CreateRecipeCommand;
import com.gastrogit.versioning.application.port.in.CreateRecipePort.RecipeDetailView;
import com.gastrogit.versioning.application.port.in.ListRecipesPort.RecipePage;
import com.gastrogit.versioning.application.port.out.BranchRepository;
import com.gastrogit.versioning.application.port.out.CommitRepository;
import com.gastrogit.versioning.application.port.out.RecipeRepository;
import com.gastrogit.versioning.domain.exception.BranchNotFoundException;
import com.gastrogit.versioning.domain.exception.CommitNotFoundException;
import com.gastrogit.versioning.domain.exception.DuplicateRecipeException;
import com.gastrogit.versioning.domain.exception.RecipeAccessDeniedException;
import com.gastrogit.versioning.domain.exception.RecipeNotFoundException;
import com.gastrogit.versioning.domain.model.Branch;
import com.gastrogit.versioning.domain.model.BranchName;
import com.gastrogit.versioning.domain.model.Commit;
import com.gastrogit.versioning.domain.model.Recipe;
import com.gastrogit.versioning.domain.model.RecipeCursor;
import com.gastrogit.versioning.domain.model.RecipeSlug;
import com.gastrogit.versioning.domain.model.RecipeVisibility;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

@ExtendWith(MockitoExtension.class)
class RecipeApplicationServiceTest {

    private static final UUID OWNER_ID = UUID.fromString("00000000-0000-0000-0000-000000000001");
    private static final UUID OTHER_USER_ID = UUID.fromString("00000000-0000-0000-0000-000000000002");
    private static final String OWNER_HANDLE_STR = "chefgordon";
    private static final UserHandle OWNER_HANDLE = UserHandle.of(OWNER_HANDLE_STR);
    private static final User OWNER_USER =
            new User(OWNER_ID, OWNER_HANDLE, "Chef Gordon", null, "hash", Instant.parse("2026-10-26T20:00:00Z"));

    @Mock
    private RecipeRepository recipeRepository;

    @Mock
    private BranchRepository branchRepository;

    @Mock
    private CommitRepository commitRepository;

    @Mock
    private GetUserProfilePort getUserProfilePort;

    @Mock
    private ManageMediaLifecyclePort manageMediaLifecyclePort;

    @Mock
    private ResolveMediaUrlPort resolveMediaUrlPort;

    private RecipeApplicationService service;

    @BeforeEach
    void setUp() {
        service = new RecipeApplicationService(
                recipeRepository,
                branchRepository,
                commitRepository,
                getUserProfilePort,
                manageMediaLifecyclePort,
                resolveMediaUrlPort);
    }

    private RecipeSnapshot createSampleSnapshot() {
        RecipeIngredient ingredient = RecipeIngredient.builder()
                .slug(IngredientSlug.of("pasta"))
                .name("Spaghetti")
                .quantity(Quantity.of("500", Unit.GRAM))
                .build();
        CookingStep step = CookingStep.builder()
                .id(StepId.of("step-1"))
                .stepNumber(1)
                .instruction("Boil salted water and cook spaghetti.")
                .durationSeconds(600)
                .build();
        CookingMetadata metadata = CookingMetadata.builder()
                .servings(4)
                .prepTimeMinutes(5)
                .cookTimeMinutes(10)
                .difficulty(Difficulty.EASY)
                .notes("Al dente")
                .build();
        return RecipeSnapshot.builder()
                .ingredients(List.of(ingredient))
                .steps(List.of(step))
                .metadata(metadata)
                .build();
    }

    private Recipe createSampleRecipe(
            UUID recipeId, UUID ownerId, String name, RecipeVisibility visibility, UUID defaultBranchId) {
        return Recipe.builder()
                .id(recipeId)
                .ownerId(ownerId)
                .name(name)
                .slug(RecipeSlug.fromName(name))
                .description("A delicious recipe")
                .visibility(visibility)
                .defaultBranchId(defaultBranchId)
                .createdAt(Instant.parse("2026-10-26T20:00:00Z"))
                .build();
    }

    private Branch createSampleBranch(UUID branchId, UUID recipeId, UUID headCommitId) {
        return Branch.builder()
                .id(branchId)
                .recipeId(recipeId)
                .name(BranchName.MAIN)
                .headCommitId(headCommitId)
                .createdAt(Instant.parse("2026-10-26T20:00:00Z"))
                .build();
    }

    private Commit createSampleCommit(UUID commitId, UUID recipeId, UUID authorId, RecipeSnapshot snapshot) {
        return Commit.createRoot(
                commitId, recipeId, authorId, "Initial recipe", snapshot, Instant.parse("2026-10-26T20:00:00Z"));
    }

    @Nested
    @DisplayName("Create Recipe")
    class CreateRecipeTests {

        @Test
        @DisplayName(
                "Scenario 1: creates recipe, root commit, main branch, binds default branch, and returns detail view")
        void createsRecipeSuccessfully() {
            RecipeSnapshot snapshot = createSampleSnapshot();
            CreateRecipeCommand command = new CreateRecipeCommand(
                    OWNER_ID,
                    "Spaghetti Carbonara",
                    "Authentic Roman Carbonara",
                    RecipeVisibility.PUBLIC,
                    "Initial recipe commit",
                    snapshot);

            when(recipeRepository.existsByOwnerIdAndSlug(eq(OWNER_ID), any(RecipeSlug.class)))
                    .thenReturn(false);
            when(recipeRepository.save(any(Recipe.class))).thenAnswer(invocation -> invocation.getArgument(0));
            when(commitRepository.saveRoot(any(Commit.class))).thenAnswer(invocation -> invocation.getArgument(0));
            when(branchRepository.save(any(Branch.class))).thenAnswer(invocation -> invocation.getArgument(0));
            when(getUserProfilePort.getById(OWNER_ID)).thenReturn(OWNER_USER);

            RecipeDetailView result = service.createRecipe(command);

            assertThat(result).isNotNull();
            assertThat(result.recipe().getName()).isEqualTo("Spaghetti Carbonara");
            assertThat(result.recipe().getSlug().getValue()).isEqualTo("spaghetti-carbonara");
            assertThat(result.recipe().getOwnerId()).isEqualTo(OWNER_ID);
            assertThat(result.ownerHandle()).isEqualTo(OWNER_HANDLE_STR);
            assertThat(result.defaultBranch()).isNotNull();
            assertThat(result.defaultBranch().getName()).isEqualTo(BranchName.MAIN);
            assertThat(result.recipe().getDefaultBranchId())
                    .isEqualTo(result.defaultBranch().getId());
            assertThat(result.headCommit()).isNotNull();
            assertThat(result.headCommit().getMessage()).isEqualTo("Initial recipe commit");
            assertThat(result.headCommit().isRoot()).isTrue();

            ArgumentCaptor<Recipe> recipeCaptor = ArgumentCaptor.forClass(Recipe.class);
            verify(recipeRepository, org.mockito.Mockito.times(2)).save(recipeCaptor.capture());
            List<Recipe> savedRecipes = recipeCaptor.getAllValues();
            assertThat(savedRecipes.get(0).getDefaultBranchId()).isNull();
            assertThat(savedRecipes.get(1).getDefaultBranchId())
                    .isEqualTo(result.defaultBranch().getId());

            verify(commitRepository).saveRoot(any(Commit.class));
            verify(branchRepository).save(any(Branch.class));
        }

        @Test
        @DisplayName("Scenario 1b: uses default commit message when initialCommitMessage is null or blank")
        void usesDefaultCommitMessageWhenNoneProvided() {
            RecipeSnapshot snapshot = createSampleSnapshot();
            CreateRecipeCommand command = new CreateRecipeCommand(
                    OWNER_ID, "Cacio e Pepe", "Simple Roman pasta", RecipeVisibility.PUBLIC, null, snapshot);

            when(recipeRepository.existsByOwnerIdAndSlug(eq(OWNER_ID), any(RecipeSlug.class)))
                    .thenReturn(false);
            when(recipeRepository.save(any(Recipe.class))).thenAnswer(invocation -> invocation.getArgument(0));
            when(commitRepository.saveRoot(any(Commit.class))).thenAnswer(invocation -> invocation.getArgument(0));
            when(branchRepository.save(any(Branch.class))).thenAnswer(invocation -> invocation.getArgument(0));
            when(getUserProfilePort.getById(OWNER_ID)).thenReturn(OWNER_USER);

            RecipeDetailView result = service.createRecipe(command);

            assertThat(result.headCommit().getMessage()).isEqualTo("Initial recipe");
        }

        @Test
        @DisplayName("Scenario 2: throws DuplicateRecipeException when slug already exists for same owner")
        void throwsDuplicateRecipeExceptionWhenSlugExists() {
            RecipeSnapshot snapshot = createSampleSnapshot();
            CreateRecipeCommand command = new CreateRecipeCommand(
                    OWNER_ID, "Spaghetti Carbonara", "Duplicate attempt", RecipeVisibility.PUBLIC, "commit", snapshot);

            when(recipeRepository.existsByOwnerIdAndSlug(eq(OWNER_ID), eq(RecipeSlug.fromName("Spaghetti Carbonara"))))
                    .thenReturn(true);

            assertThatThrownBy(() -> service.createRecipe(command))
                    .isInstanceOf(DuplicateRecipeException.class)
                    .hasMessageContaining(
                            "Recipe with slug 'spaghetti-carbonara' already exists for owner " + OWNER_ID);

            verify(recipeRepository, never()).save(any());
            verify(commitRepository, never()).saveRoot(any());
            verify(branchRepository, never()).save(any());
        }

        @Test
        @DisplayName("Scenario 2b: throws RecipeNotFoundException when owner is not found on createRecipe")
        void throwsRecipeNotFoundExceptionWhenOwnerNotFoundOnCreate() {
            RecipeSnapshot snapshot = createSampleSnapshot();
            CreateRecipeCommand command = new CreateRecipeCommand(
                    OWNER_ID, "Spaghetti Carbonara", "Auth error", RecipeVisibility.PUBLIC, "commit", snapshot);

            when(recipeRepository.existsByOwnerIdAndSlug(eq(OWNER_ID), any(RecipeSlug.class)))
                    .thenReturn(false);
            when(recipeRepository.save(any(Recipe.class))).thenAnswer(invocation -> invocation.getArgument(0));
            when(commitRepository.saveRoot(any(Commit.class))).thenAnswer(invocation -> invocation.getArgument(0));
            when(branchRepository.save(any(Branch.class))).thenAnswer(invocation -> invocation.getArgument(0));
            when(getUserProfilePort.getById(OWNER_ID))
                    .thenThrow(new UserNotFoundException("User not found: " + OWNER_ID));

            assertThatThrownBy(() -> service.createRecipe(command))
                    .isInstanceOf(RecipeNotFoundException.class)
                    .hasMessageContaining("User not found: " + OWNER_ID);
        }

        @Test
        void shouldHydrateAuthoritativeMediaMetadataAndAttachCommitMediaRefsOnCreateRecipe() {
            UUID coverId = UUID.randomUUID();
            UUID stepPhotoId = UUID.randomUUID();
            UUID avatarId = UUID.randomUUID();
            String forgedSha = "f".repeat(64);
            String authoritativeCoverSha = "1".repeat(64);
            String authoritativeStepSha = "2".repeat(64);

            User ownerWithAvatar =
                    OWNER_USER.toBuilder().avatarMediaId(avatarId).build();
            RecipeSnapshot snapshotWithForgedMedia = createSampleSnapshot().toBuilder()
                    .coverPhoto(new MediaRef(coverId, forgedSha, 10, 10, "Cover shot"))
                    .steps(List.of(CookingStep.builder()
                            .id(StepId.of("step-1"))
                            .stepNumber(1)
                            .instruction("Boil salted water and cook spaghetti.")
                            .durationSeconds(600)
                            .photo(new MediaRef(stepPhotoId, forgedSha, 20, 20, "Boiling pot"))
                            .build()))
                    .build();
            CreateRecipeCommand command = new CreateRecipeCommand(
                    OWNER_ID,
                    "Spaghetti Carbonara",
                    "Authentic Roman Carbonara",
                    RecipeVisibility.PUBLIC,
                    "Initial recipe commit",
                    snapshotWithForgedMedia);

            Map<UUID, ValidatedMediaMetadata> validated = Map.of(
                    coverId,
                    ValidatedMediaMetadata.builder()
                            .mediaId(coverId)
                            .sha256(authoritativeCoverSha)
                            .width(1600)
                            .height(900)
                            .build(),
                    stepPhotoId,
                    ValidatedMediaMetadata.builder()
                            .mediaId(stepPhotoId)
                            .sha256(authoritativeStepSha)
                            .width(1200)
                            .height(800)
                            .build());
            SignedMediaUrl coverUrl =
                    new SignedMediaUrl("https://cdn.example.com/cover.webp", Instant.parse("2026-10-26T21:00:00Z"));
            SignedMediaUrl stepUrl =
                    new SignedMediaUrl("https://cdn.example.com/step.webp", Instant.parse("2026-10-26T21:00:00Z"));
            SignedMediaUrl avatarUrl =
                    new SignedMediaUrl("https://cdn.example.com/avatar.webp", Instant.parse("2026-10-26T21:00:00Z"));

            when(recipeRepository.existsByOwnerIdAndSlug(eq(OWNER_ID), any(RecipeSlug.class)))
                    .thenReturn(false);
            when(manageMediaLifecyclePort.validateRecipeMediaRefs(OWNER_ID, Set.of(coverId, stepPhotoId), Set.of()))
                    .thenReturn(validated);
            when(recipeRepository.save(any(Recipe.class))).thenAnswer(invocation -> invocation.getArgument(0));
            when(commitRepository.saveRoot(any(Commit.class))).thenAnswer(invocation -> invocation.getArgument(0));
            when(branchRepository.save(any(Branch.class))).thenAnswer(invocation -> invocation.getArgument(0));
            when(getUserProfilePort.getById(OWNER_ID)).thenReturn(ownerWithAvatar);
            when(resolveMediaUrlPort.resolveReadableUrls(
                            Set.of(coverId, stepPhotoId, avatarId), CacheVisibility.PUBLIC))
                    .thenReturn(Map.of(coverId, coverUrl, stepPhotoId, stepUrl, avatarId, avatarUrl));

            RecipeDetailView result = service.createRecipe(command);

            ArgumentCaptor<Commit> commitCaptor = ArgumentCaptor.forClass(Commit.class);
            verify(commitRepository).saveRoot(commitCaptor.capture());
            Commit savedCommit = commitCaptor.getValue();
            assertThat(savedCommit.getSnapshot().getCoverPhoto().getSha256()).isEqualTo(authoritativeCoverSha);
            assertThat(savedCommit.getSnapshot().getCoverPhoto().getWidth()).isEqualTo(1600);
            assertThat(savedCommit.getSnapshot().getCoverPhoto().getHeight()).isEqualTo(900);
            assertThat(savedCommit.getSnapshot().getSteps().get(0).getPhoto().getSha256())
                    .isEqualTo(authoritativeStepSha);
            assertThat(savedCommit.getSnapshot().getSteps().get(0).getPhoto().getWidth())
                    .isEqualTo(1200);
            assertThat(savedCommit.getSnapshot().getSteps().get(0).getPhoto().getHeight())
                    .isEqualTo(800);

            verify(manageMediaLifecyclePort).attachCommitMediaRefs(savedCommit.getId(), Set.of(coverId, stepPhotoId));
            assertThat(result.coverPhoto()).isEqualTo(savedCommit.getSnapshot().getCoverPhoto());
            assertThat(result.ownerAvatarMediaId()).isEqualTo(avatarId);
            assertThat(result.signedMediaUrls()).containsEntry(coverId, coverUrl);
            assertThat(result.signedMediaUrls()).containsEntry(avatarId, avatarUrl);
        }

        @Test
        void shouldRejectCreateRecipeWhenMediaAccessDenied() {
            UUID foreignMediaId = UUID.randomUUID();
            RecipeSnapshot snapshot = createSampleSnapshot().toBuilder()
                    .coverPhoto(MediaRef.forReference(foreignMediaId, "Stolen photo"))
                    .build();
            CreateRecipeCommand command = new CreateRecipeCommand(
                    OWNER_ID, "Stolen Recipe", "Nope", RecipeVisibility.PUBLIC, "commit", snapshot);

            when(recipeRepository.existsByOwnerIdAndSlug(eq(OWNER_ID), any(RecipeSlug.class)))
                    .thenReturn(false);
            when(manageMediaLifecyclePort.validateRecipeMediaRefs(OWNER_ID, Set.of(foreignMediaId), Set.of()))
                    .thenThrow(new MediaAccessDeniedException("Access denied to media asset: " + foreignMediaId));

            assertThatThrownBy(() -> service.createRecipe(command))
                    .isInstanceOf(MediaAccessDeniedException.class)
                    .hasMessageContaining(foreignMediaId.toString());

            verify(recipeRepository, never()).save(any());
            verify(commitRepository, never()).saveRoot(any());
            verify(branchRepository, never()).save(any());
            verify(manageMediaLifecyclePort, never()).attachCommitMediaRefs(any(), any());
        }
    }

    @Nested
    @DisplayName("Get Recipe By Owner And Slug")
    class GetRecipeTests {

        @Test
        @DisplayName("Scenario 3: returns RecipeDetailView for public recipe when anonymous or any user")
        void returnsDetailForPublicRecipe() {
            UUID recipeId = UUID.randomUUID();
            UUID branchId = UUID.randomUUID();
            UUID commitId = UUID.randomUUID();
            RecipeSnapshot snapshot = createSampleSnapshot();
            Recipe recipe =
                    createSampleRecipe(recipeId, OWNER_ID, "Pasta Carbonara", RecipeVisibility.PUBLIC, branchId);
            Branch branch = createSampleBranch(branchId, recipeId, commitId);
            Commit commit = createSampleCommit(commitId, recipeId, OWNER_ID, snapshot);

            when(getUserProfilePort.getByHandle(OWNER_HANDLE_STR)).thenReturn(OWNER_USER);
            when(recipeRepository.findByOwnerIdAndSlug(OWNER_ID, RecipeSlug.of("pasta-carbonara")))
                    .thenReturn(Optional.of(recipe));
            when(branchRepository.findById(branchId)).thenReturn(Optional.of(branch));
            when(commitRepository.findById(commitId)).thenReturn(Optional.of(commit));

            // Anonymous requester
            RecipeDetailView result = service.getByOwnerAndSlug(OWNER_HANDLE_STR, "pasta-carbonara", null);
            assertThat(result).isNotNull();
            assertThat(result.recipe()).isEqualTo(recipe);
            assertThat(result.ownerHandle()).isEqualTo(OWNER_HANDLE_STR);
            assertThat(result.defaultBranch()).isEqualTo(branch);
            assertThat(result.headCommit()).isEqualTo(commit);

            // Other user requester
            RecipeDetailView resultOther =
                    service.getByOwnerAndSlug(OWNER_HANDLE_STR, "pasta-carbonara", OTHER_USER_ID);
            assertThat(resultOther).isNotNull();
        }

        @Test
        @DisplayName("Scenario 4: returns RecipeDetailView for private recipe when requester is owner")
        void returnsDetailForPrivateRecipeWhenRequesterIsOwner() {
            UUID recipeId = UUID.randomUUID();
            UUID branchId = UUID.randomUUID();
            UUID commitId = UUID.randomUUID();
            RecipeSnapshot snapshot = createSampleSnapshot();
            Recipe recipe = createSampleRecipe(recipeId, OWNER_ID, "Secret Recipe", RecipeVisibility.PRIVATE, branchId);
            Branch branch = createSampleBranch(branchId, recipeId, commitId);
            Commit commit = createSampleCommit(commitId, recipeId, OWNER_ID, snapshot);

            when(getUserProfilePort.getByHandle(OWNER_HANDLE_STR)).thenReturn(OWNER_USER);
            when(recipeRepository.findByOwnerIdAndSlug(OWNER_ID, RecipeSlug.of("secret-recipe")))
                    .thenReturn(Optional.of(recipe));
            when(branchRepository.findById(branchId)).thenReturn(Optional.of(branch));
            when(commitRepository.findById(commitId)).thenReturn(Optional.of(commit));

            RecipeDetailView result = service.getByOwnerAndSlug(OWNER_HANDLE_STR, "secret-recipe", OWNER_ID);
            assertThat(result).isNotNull();
            assertThat(result.recipe()).isEqualTo(recipe);
        }

        @Test
        @DisplayName("Scenario 5: throws RecipeAccessDeniedException for private recipe when requester is not owner")
        void throwsAccessDeniedForPrivateRecipeWhenNotOwner() {
            UUID recipeId = UUID.randomUUID();
            UUID branchId = UUID.randomUUID();
            Recipe recipe = createSampleRecipe(recipeId, OWNER_ID, "Secret Recipe", RecipeVisibility.PRIVATE, branchId);

            when(getUserProfilePort.getByHandle(OWNER_HANDLE_STR)).thenReturn(OWNER_USER);
            when(recipeRepository.findByOwnerIdAndSlug(OWNER_ID, RecipeSlug.of("secret-recipe")))
                    .thenReturn(Optional.of(recipe));

            // Anonymous
            assertThatThrownBy(() -> service.getByOwnerAndSlug(OWNER_HANDLE_STR, "secret-recipe", null))
                    .isInstanceOf(RecipeAccessDeniedException.class)
                    .hasMessageContaining("Access denied to private recipe: chefgordon/secret-recipe");

            // Different user
            assertThatThrownBy(() -> service.getByOwnerAndSlug(OWNER_HANDLE_STR, "secret-recipe", OTHER_USER_ID))
                    .isInstanceOf(RecipeAccessDeniedException.class)
                    .hasMessageContaining("Access denied to private recipe: chefgordon/secret-recipe");

            verify(branchRepository, never()).findById(any());
            verify(commitRepository, never()).findById(any());
        }

        @Test
        @DisplayName("Scenario 6: throws RecipeNotFoundException when user handle does not exist")
        void throwsNotFoundWhenUserDoesNotExist() {
            when(getUserProfilePort.getByHandle("unknownuser"))
                    .thenThrow(new UserNotFoundException("User not found with handle: unknownuser"));

            assertThatThrownBy(() -> service.getByOwnerAndSlug("unknownuser", "carbonara", OWNER_ID))
                    .isInstanceOf(RecipeNotFoundException.class)
                    .hasMessageContaining("Recipe not found: unknownuser/carbonara");
        }

        @Test
        @DisplayName("Scenario 6b: throws RecipeNotFoundException when recipe slug does not exist")
        void throwsNotFoundWhenRecipeDoesNotExist() {
            when(getUserProfilePort.getByHandle(OWNER_HANDLE_STR)).thenReturn(OWNER_USER);
            when(recipeRepository.findByOwnerIdAndSlug(OWNER_ID, RecipeSlug.of("nonexistent")))
                    .thenReturn(Optional.empty());

            assertThatThrownBy(() -> service.getByOwnerAndSlug(OWNER_HANDLE_STR, "nonexistent", OWNER_ID))
                    .isInstanceOf(RecipeNotFoundException.class)
                    .hasMessageContaining("Recipe not found: chefgordon/nonexistent");
        }

        @Test
        @DisplayName("Scenario 6c: throws RecipeNotFoundException when recipe slug format is invalid")
        void throwsNotFoundWhenSlugIsInvalid() {
            when(getUserProfilePort.getByHandle(OWNER_HANDLE_STR)).thenReturn(OWNER_USER);

            assertThatThrownBy(() -> service.getByOwnerAndSlug(OWNER_HANDLE_STR, "---", OWNER_ID))
                    .isInstanceOf(RecipeNotFoundException.class)
                    .hasMessageContaining("Recipe not found: chefgordon/---");
        }

        @Test
        @DisplayName("Scenario 6d: throws BranchNotFoundException when default branch cannot be found")
        void throwsBranchNotFoundExceptionWhenBranchMissing() {
            UUID recipeId = UUID.randomUUID();
            UUID branchId = UUID.randomUUID();
            Recipe recipe =
                    createSampleRecipe(recipeId, OWNER_ID, "Pasta Carbonara", RecipeVisibility.PUBLIC, branchId);

            when(getUserProfilePort.getByHandle(OWNER_HANDLE_STR)).thenReturn(OWNER_USER);
            when(recipeRepository.findByOwnerIdAndSlug(OWNER_ID, RecipeSlug.of("pasta-carbonara")))
                    .thenReturn(Optional.of(recipe));
            when(branchRepository.findById(branchId)).thenReturn(Optional.empty());

            assertThatThrownBy(() -> service.getByOwnerAndSlug(OWNER_HANDLE_STR, "pasta-carbonara", null))
                    .isInstanceOf(BranchNotFoundException.class)
                    .hasMessageContaining("Default branch not found for recipe: " + recipeId);
        }

        @Test
        @DisplayName("Scenario 6e: throws CommitNotFoundException when head commit cannot be found")
        void throwsCommitNotFoundExceptionWhenCommitMissing() {
            UUID recipeId = UUID.randomUUID();
            UUID branchId = UUID.randomUUID();
            UUID commitId = UUID.randomUUID();
            Recipe recipe =
                    createSampleRecipe(recipeId, OWNER_ID, "Pasta Carbonara", RecipeVisibility.PUBLIC, branchId);
            Branch branch = createSampleBranch(branchId, recipeId, commitId);

            when(getUserProfilePort.getByHandle(OWNER_HANDLE_STR)).thenReturn(OWNER_USER);
            when(recipeRepository.findByOwnerIdAndSlug(OWNER_ID, RecipeSlug.of("pasta-carbonara")))
                    .thenReturn(Optional.of(recipe));
            when(branchRepository.findById(branchId)).thenReturn(Optional.of(branch));
            when(commitRepository.findById(commitId)).thenReturn(Optional.empty());

            assertThatThrownBy(() -> service.getByOwnerAndSlug(OWNER_HANDLE_STR, "pasta-carbonara", null))
                    .isInstanceOf(CommitNotFoundException.class)
                    .hasMessageContaining("Head commit not found for branch: " + branchId);
        }
    }

    @Nested
    @DisplayName("Update Recipe Visibility")
    class UpdateVisibilityTests {

        @Test
        @DisplayName("Scenario 7a: updates visibility when requester is owner")
        void updatesVisibilitySuccessfully() {
            UUID recipeId = UUID.randomUUID();
            UUID branchId = UUID.randomUUID();
            UUID commitId = UUID.randomUUID();
            RecipeSnapshot snapshot = createSampleSnapshot();
            Recipe originalRecipe =
                    createSampleRecipe(recipeId, OWNER_ID, "Carbonara", RecipeVisibility.PUBLIC, branchId);
            Branch branch = createSampleBranch(branchId, recipeId, commitId);
            Commit commit = createSampleCommit(commitId, recipeId, OWNER_ID, snapshot);

            when(getUserProfilePort.getByHandle(OWNER_HANDLE_STR)).thenReturn(OWNER_USER);
            when(recipeRepository.findByOwnerIdAndSlug(OWNER_ID, RecipeSlug.of("carbonara")))
                    .thenReturn(Optional.of(originalRecipe));
            when(recipeRepository.save(any(Recipe.class))).thenAnswer(invocation -> invocation.getArgument(0));
            when(branchRepository.findById(branchId)).thenReturn(Optional.of(branch));
            when(commitRepository.findById(commitId)).thenReturn(Optional.of(commit));

            RecipeDetailView result =
                    service.updateVisibility(OWNER_HANDLE_STR, "carbonara", OWNER_ID, RecipeVisibility.PRIVATE);

            assertThat(result).isNotNull();
            assertThat(result.recipe().getVisibility()).isEqualTo(RecipeVisibility.PRIVATE);

            ArgumentCaptor<Recipe> captor = ArgumentCaptor.forClass(Recipe.class);
            verify(recipeRepository).save(captor.capture());
            assertThat(captor.getValue().getVisibility()).isEqualTo(RecipeVisibility.PRIVATE);
        }

        @Test
        @DisplayName("Scenario 7b: throws RecipeAccessDeniedException when requester is not owner")
        void throwsAccessDeniedWhenUpdatingVisibilityAndNotOwner() {
            UUID recipeId = UUID.randomUUID();
            UUID branchId = UUID.randomUUID();
            Recipe originalRecipe =
                    createSampleRecipe(recipeId, OWNER_ID, "Carbonara", RecipeVisibility.PUBLIC, branchId);

            when(getUserProfilePort.getByHandle(OWNER_HANDLE_STR)).thenReturn(OWNER_USER);
            when(recipeRepository.findByOwnerIdAndSlug(OWNER_ID, RecipeSlug.of("carbonara")))
                    .thenReturn(Optional.of(originalRecipe));

            assertThatThrownBy(() -> service.updateVisibility(
                            OWNER_HANDLE_STR, "carbonara", OTHER_USER_ID, RecipeVisibility.PRIVATE))
                    .isInstanceOf(RecipeAccessDeniedException.class)
                    .hasMessageContaining("Must be owner to update visibility");

            verify(recipeRepository, never()).save(any());
        }

        @Test
        @DisplayName("Scenario 7c: throws RecipeNotFoundException when user or recipe not found")
        void throwsNotFoundWhenUserOrRecipeMissing() {
            when(getUserProfilePort.getByHandle("nonexistent")).thenThrow(new UserNotFoundException("User not found"));

            assertThatThrownBy(() ->
                            service.updateVisibility("nonexistent", "carbonara", OWNER_ID, RecipeVisibility.PRIVATE))
                    .isInstanceOf(RecipeNotFoundException.class)
                    .hasMessageContaining("Recipe not found: nonexistent/carbonara");
        }
    }

    @Nested
    @DisplayName("Delete Recipe")
    class DeleteRecipeTests {

        @Test
        @DisplayName("Scenario 8a: deletes recipe when requester is owner")
        void deletesRecipeSuccessfully() {
            UUID recipeId = UUID.randomUUID();
            UUID branchId = UUID.randomUUID();
            Recipe recipe = createSampleRecipe(recipeId, OWNER_ID, "Carbonara", RecipeVisibility.PUBLIC, branchId);

            when(getUserProfilePort.getByHandle(OWNER_HANDLE_STR)).thenReturn(OWNER_USER);
            when(recipeRepository.findByOwnerIdAndSlug(OWNER_ID, RecipeSlug.of("carbonara")))
                    .thenReturn(Optional.of(recipe));

            service.deleteRecipe(OWNER_HANDLE_STR, "carbonara", OWNER_ID);

            verify(recipeRepository).deleteById(recipeId);
        }

        @Test
        @DisplayName("Scenario 8b: throws RecipeAccessDeniedException when requester is not owner")
        void throwsAccessDeniedWhenDeletingAndNotOwner() {
            UUID recipeId = UUID.randomUUID();
            UUID branchId = UUID.randomUUID();
            Recipe recipe = createSampleRecipe(recipeId, OWNER_ID, "Carbonara", RecipeVisibility.PUBLIC, branchId);

            when(getUserProfilePort.getByHandle(OWNER_HANDLE_STR)).thenReturn(OWNER_USER);
            when(recipeRepository.findByOwnerIdAndSlug(OWNER_ID, RecipeSlug.of("carbonara")))
                    .thenReturn(Optional.of(recipe));

            assertThatThrownBy(() -> service.deleteRecipe(OWNER_HANDLE_STR, "carbonara", OTHER_USER_ID))
                    .isInstanceOf(RecipeAccessDeniedException.class)
                    .hasMessageContaining("Must be owner to delete recipe");

            verify(recipeRepository, never()).deleteById(any());
        }

        @Test
        @DisplayName("Scenario 8c: throws RecipeNotFoundException when user or recipe not found")
        void throwsNotFoundWhenUserOrRecipeMissing() {
            when(getUserProfilePort.getByHandle(OWNER_HANDLE_STR)).thenReturn(OWNER_USER);
            when(recipeRepository.findByOwnerIdAndSlug(OWNER_ID, RecipeSlug.of("carbonara")))
                    .thenReturn(Optional.empty());

            assertThatThrownBy(() -> service.deleteRecipe(OWNER_HANDLE_STR, "carbonara", OWNER_ID))
                    .isInstanceOf(RecipeNotFoundException.class)
                    .hasMessageContaining("Recipe not found: chefgordon/carbonara");

            verify(recipeRepository, never()).deleteById(any());
        }
    }

    @Nested
    @DisplayName("List My Recipes")
    class ListMyRecipesTests {

        @Test
        @DisplayName("Scenario 9: queries owner recipes and returns paginated page with hasMore and nextCursor")
        void returnsPaginatedRecipesWithNextCursor() {
            Instant t1 = Instant.parse("2026-10-26T20:00:00Z");
            Instant t2 = Instant.parse("2026-10-26T19:00:00Z");
            Instant t3 = Instant.parse("2026-10-26T18:00:00Z");
            UUID id1 = UUID.randomUUID();
            UUID id2 = UUID.randomUUID();
            UUID id3 = UUID.randomUUID();

            Recipe r1 = Recipe.builder()
                    .id(id1)
                    .ownerId(OWNER_ID)
                    .name("R1")
                    .visibility(RecipeVisibility.PUBLIC)
                    .createdAt(t1)
                    .build();
            Recipe r2 = Recipe.builder()
                    .id(id2)
                    .ownerId(OWNER_ID)
                    .name("R2")
                    .visibility(RecipeVisibility.PUBLIC)
                    .createdAt(t2)
                    .build();
            Recipe r3 = Recipe.builder()
                    .id(id3)
                    .ownerId(OWNER_ID)
                    .name("R3")
                    .visibility(RecipeVisibility.PUBLIC)
                    .createdAt(t3)
                    .build();

            when(getUserProfilePort.getById(OWNER_ID)).thenReturn(OWNER_USER);
            when(recipeRepository.findByOwnerId(OWNER_ID, null, null, 3)).thenReturn(List.of(r1, r2, r3));

            RecipePage page = service.listMyRecipes(OWNER_ID, null, 2);

            assertThat(page.hasMore()).isTrue();
            assertThat(page.items()).hasSize(2);
            assertThat(page.items().get(0).recipe()).isEqualTo(r1);
            assertThat(page.items().get(0).ownerHandle()).isEqualTo(OWNER_HANDLE_STR);
            assertThat(page.items().get(1).recipe()).isEqualTo(r2);

            RecipeCursor expectedCursor = new RecipeCursor(t2, id2);
            assertThat(page.nextCursor()).isEqualTo(expectedCursor.encode());
        }

        @Test
        @DisplayName("Scenario 9b: returns hasMore=false and nextCursor=null when total items <= limit")
        void returnsNoMoreWhenItemsEqualOrLessThanLimit() {
            Instant t1 = Instant.parse("2026-10-26T20:00:00Z");
            UUID id1 = UUID.randomUUID();
            Recipe r1 = Recipe.builder()
                    .id(id1)
                    .ownerId(OWNER_ID)
                    .name("R1")
                    .visibility(RecipeVisibility.PUBLIC)
                    .createdAt(t1)
                    .build();

            when(getUserProfilePort.getById(OWNER_ID)).thenReturn(OWNER_USER);
            when(recipeRepository.findByOwnerId(OWNER_ID, null, null, 3)).thenReturn(List.of(r1));

            RecipePage page = service.listMyRecipes(OWNER_ID, null, 2);

            assertThat(page.hasMore()).isFalse();
            assertThat(page.nextCursor()).isNull();
            assertThat(page.items()).hasSize(1);
        }

        @Test
        @DisplayName("Scenario 9c: passes decoded cursor createdAt and id to repository")
        void passesDecodedCursorToRepository() {
            Instant cursorTime = Instant.parse("2026-10-26T15:30:00Z");
            UUID cursorId = UUID.randomUUID();
            String cursor = new RecipeCursor(cursorTime, cursorId).encode();

            when(getUserProfilePort.getById(OWNER_ID)).thenReturn(OWNER_USER);
            when(recipeRepository.findByOwnerId(OWNER_ID, cursorTime, cursorId, 6))
                    .thenReturn(List.of());

            RecipePage page = service.listMyRecipes(OWNER_ID, cursor, 5);

            assertThat(page.items()).isEmpty();
            assertThat(page.hasMore()).isFalse();
            assertThat(page.nextCursor()).isNull();
            verify(recipeRepository).findByOwnerId(OWNER_ID, cursorTime, cursorId, 6);
        }

        @Test
        @DisplayName("Scenario 9d: throws RecipeNotFoundException when owner is not found on listMyRecipes")
        void throwsRecipeNotFoundExceptionWhenOwnerNotFoundOnListMy() {
            when(getUserProfilePort.getById(OWNER_ID))
                    .thenThrow(new UserNotFoundException("User not found: " + OWNER_ID));

            assertThatThrownBy(() -> service.listMyRecipes(OWNER_ID, null, 5))
                    .isInstanceOf(RecipeNotFoundException.class)
                    .hasMessageContaining("User not found: " + OWNER_ID);
        }
    }

    @Nested
    @DisplayName("List User Recipes")
    class ListUserRecipesTests {

        @Test
        @DisplayName("Scenario 10a: queries all recipes when requester is owner")
        void queriesAllRecipesWhenRequesterIsOwner() {
            when(getUserProfilePort.getByHandle(OWNER_HANDLE_STR)).thenReturn(OWNER_USER);
            when(recipeRepository.findByOwnerId(OWNER_ID, null, null, 11)).thenReturn(List.of());

            RecipePage page = service.listUserRecipes(OWNER_HANDLE_STR, OWNER_ID, null, 10);

            assertThat(page.items()).isEmpty();
            verify(recipeRepository).findByOwnerId(OWNER_ID, null, null, 11);
            verify(recipeRepository, never())
                    .findPublicByOwnerId(any(), any(), any(), org.mockito.ArgumentMatchers.anyInt());
        }

        @Test
        @DisplayName(
                "Scenario 10b: queries only public recipes when requester is not owner (different user or anonymous)")
        void queriesOnlyPublicRecipesWhenRequesterIsNotOwner() {
            when(getUserProfilePort.getByHandle(OWNER_HANDLE_STR)).thenReturn(OWNER_USER);
            when(recipeRepository.findPublicByOwnerId(OWNER_ID, null, null, 11)).thenReturn(List.of());

            // Other user
            RecipePage pageOther = service.listUserRecipes(OWNER_HANDLE_STR, OTHER_USER_ID, null, 10);
            assertThat(pageOther.items()).isEmpty();
            verify(recipeRepository).findPublicByOwnerId(OWNER_ID, null, null, 11);

            // Anonymous (null requester)
            RecipePage pageAnon = service.listUserRecipes(OWNER_HANDLE_STR, null, null, 10);
            assertThat(pageAnon.items()).isEmpty();
            verify(recipeRepository, org.mockito.Mockito.times(2)).findPublicByOwnerId(OWNER_ID, null, null, 11);

            verify(recipeRepository, never()).findByOwnerId(any(), any(), any(), org.mockito.ArgumentMatchers.anyInt());
        }

        @Test
        @DisplayName("Scenario 10c: throws RecipeNotFoundException when user handle does not exist")
        void throwsNotFoundWhenUserNotFound() {
            when(getUserProfilePort.getByHandle("unknown"))
                    .thenThrow(new UserNotFoundException("User not found with handle: unknown"));

            assertThatThrownBy(() -> service.listUserRecipes("unknown", null, null, 10))
                    .isInstanceOf(RecipeNotFoundException.class)
                    .hasMessageContaining("User not found: unknown");
        }

        @Test
        void shouldBatchResolveCoverPhotosAndOwnerAvatarOnListRecipes() {
            UUID avatarId = UUID.randomUUID();
            UUID coverId1 = UUID.randomUUID();
            UUID coverId2 = UUID.randomUUID();
            UUID recipeId1 = UUID.randomUUID();
            UUID recipeId2 = UUID.randomUUID();
            User ownerWithAvatar =
                    OWNER_USER.toBuilder().avatarMediaId(avatarId).build();
            Recipe r1 =
                    createSampleRecipe(recipeId1, OWNER_ID, "Carbonara", RecipeVisibility.PUBLIC, UUID.randomUUID());
            Recipe r2 =
                    createSampleRecipe(recipeId2, OWNER_ID, "Amatriciana", RecipeVisibility.PUBLIC, UUID.randomUUID());
            MediaRef cover1 = new MediaRef(coverId1, "1".repeat(64), 1200, 800, "Carbonara cover");
            MediaRef cover2 = new MediaRef(coverId2, "2".repeat(64), 1200, 800, "Amatriciana cover");
            SignedMediaUrl url1 =
                    new SignedMediaUrl("https://cdn.example.com/1.webp", Instant.parse("2026-10-26T21:00:00Z"));
            SignedMediaUrl url2 =
                    new SignedMediaUrl("https://cdn.example.com/2.webp", Instant.parse("2026-10-26T21:00:00Z"));
            SignedMediaUrl avatarUrl =
                    new SignedMediaUrl("https://cdn.example.com/avatar.webp", Instant.parse("2026-10-26T21:00:00Z"));

            when(getUserProfilePort.getByHandle(OWNER_HANDLE_STR)).thenReturn(ownerWithAvatar);
            when(recipeRepository.findPublicByOwnerId(OWNER_ID, null, null, 11)).thenReturn(List.of(r1, r2));
            when(commitRepository.findDefaultBranchHeadCoverPhotos(List.of(recipeId1, recipeId2)))
                    .thenReturn(Map.of(recipeId1, cover1, recipeId2, cover2));
            when(resolveMediaUrlPort.resolveReadableUrls(Set.of(coverId1, coverId2, avatarId), CacheVisibility.PUBLIC))
                    .thenReturn(Map.of(coverId1, url1, coverId2, url2, avatarId, avatarUrl));

            RecipePage page = service.listUserRecipes(OWNER_HANDLE_STR, OTHER_USER_ID, null, 10);

            assertThat(page.items()).hasSize(2);
            assertThat(page.items().get(0).coverPhoto()).isEqualTo(cover1);
            assertThat(page.items().get(0).ownerAvatarMediaId()).isEqualTo(avatarId);
            assertThat(page.items().get(0).signedMediaUrls()).containsEntry(coverId1, url1);
            assertThat(page.items().get(1).coverPhoto()).isEqualTo(cover2);
            assertThat(page.items().get(1).signedMediaUrls()).containsEntry(avatarId, avatarUrl);
            verify(resolveMediaUrlPort, org.mockito.Mockito.times(1))
                    .resolveReadableUrls(Set.of(coverId1, coverId2, avatarId), CacheVisibility.PUBLIC);
        }

        @Test
        void shouldResolvePrivateCacheVisibilityWhenOwnerListsOwnRecipes() {
            UUID avatarId = UUID.randomUUID();
            UUID recipeId = UUID.randomUUID();
            UUID coverId = UUID.randomUUID();
            User ownerWithAvatar =
                    OWNER_USER.toBuilder().avatarMediaId(avatarId).build();
            Recipe r1 =
                    createSampleRecipe(recipeId, OWNER_ID, "Secret Dish", RecipeVisibility.PRIVATE, UUID.randomUUID());
            MediaRef cover = new MediaRef(coverId, "3".repeat(64), 800, 600, "Secret cover");
            SignedMediaUrl signedCover =
                    new SignedMediaUrl("https://cdn.example.com/private.webp", Instant.parse("2026-10-26T21:00:00Z"));

            when(getUserProfilePort.getById(OWNER_ID)).thenReturn(ownerWithAvatar);
            when(recipeRepository.findByOwnerId(OWNER_ID, null, null, 11)).thenReturn(List.of(r1));
            when(commitRepository.findDefaultBranchHeadCoverPhotos(List.of(recipeId)))
                    .thenReturn(Map.of(recipeId, cover));
            when(resolveMediaUrlPort.resolveReadableUrls(Set.of(coverId, avatarId), CacheVisibility.PRIVATE))
                    .thenReturn(Map.of(coverId, signedCover));

            RecipePage page = service.listMyRecipes(OWNER_ID, null, 10);

            assertThat(page.items()).hasSize(1);
            assertThat(page.items().get(0).signedMediaUrls()).containsEntry(coverId, signedCover);
            verify(resolveMediaUrlPort).resolveReadableUrls(Set.of(coverId, avatarId), CacheVisibility.PRIVATE);
        }
    }
}
