package com.gastrogit.versioning.application.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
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
import com.gastrogit.kitchen.domain.model.Quantity;
import com.gastrogit.kitchen.domain.model.RecipeIngredient;
import com.gastrogit.kitchen.domain.model.RecipeSnapshot;
import com.gastrogit.kitchen.domain.model.StepId;
import com.gastrogit.kitchen.domain.model.Unit;
import com.gastrogit.versioning.application.port.in.CreateCommitPort.CommitResult;
import com.gastrogit.versioning.application.port.in.CreateCommitPort.CreateCommitCommand;
import com.gastrogit.versioning.application.port.in.GetCommitHistoryPort.CommitHistoryPage;
import com.gastrogit.versioning.application.port.in.GetCommitHistoryPort.HistoryQuery;
import com.gastrogit.versioning.application.port.in.GetCommitPort.CommitView;
import com.gastrogit.versioning.application.port.out.BranchRepository;
import com.gastrogit.versioning.application.port.out.CommitRepository;
import com.gastrogit.versioning.application.port.out.RecipeRepository;
import com.gastrogit.versioning.domain.exception.BranchNotFoundException;
import com.gastrogit.versioning.domain.exception.CommitNotFoundException;
import com.gastrogit.versioning.domain.exception.InvalidCommitException;
import com.gastrogit.versioning.domain.exception.NonFastForwardException;
import com.gastrogit.versioning.domain.exception.RecipeAccessDeniedException;
import com.gastrogit.versioning.domain.exception.RecipeNotFoundException;
import com.gastrogit.versioning.domain.model.Branch;
import com.gastrogit.versioning.domain.model.BranchName;
import com.gastrogit.versioning.domain.model.Commit;
import com.gastrogit.versioning.domain.model.CommitHash;
import com.gastrogit.versioning.domain.model.Recipe;
import com.gastrogit.versioning.domain.model.RecipeSlug;
import com.gastrogit.versioning.domain.model.RecipeVisibility;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;

class CommitApplicationServiceTest {

    private final RecipeRepository recipeRepository = mock(RecipeRepository.class);
    private final BranchRepository branchRepository = mock(BranchRepository.class);
    private final CommitRepository commitRepository = mock(CommitRepository.class);
    private final GetUserProfilePort getUserProfilePort = mock(GetUserProfilePort.class);

    private final CommitApplicationService service =
            new CommitApplicationService(recipeRepository, branchRepository, commitRepository, getUserProfilePort);

    private UUID ownerId;
    private UUID otherUserId;
    private String ownerHandleStr;
    private User ownerUser;
    private UUID recipeId;
    private String recipeSlugStr;
    private RecipeSlug recipeSlug;
    private Recipe publicRecipe;
    private Recipe privateRecipe;
    private UUID rootCommitId;
    private Commit rootCommit;
    private UUID mainBranchId;
    private Branch mainBranch;
    private RecipeSnapshot initialSnapshot;
    private RecipeSnapshot modifiedSnapshot;

    @BeforeEach
    void setUp() {
        ownerId = UUID.randomUUID();
        otherUserId = UUID.randomUUID();
        ownerHandleStr = "oscar";
        ownerUser = new User(ownerId, UserHandle.of(ownerHandleStr), "Oscar", null, "hash", Instant.now());

        recipeId = UUID.randomUUID();
        recipeSlugStr = "carbonara";
        recipeSlug = RecipeSlug.of(recipeSlugStr);
        mainBranchId = UUID.randomUUID();
        rootCommitId = UUID.randomUUID();

        initialSnapshot = createSnapshot(100);
        modifiedSnapshot = createSnapshot(150);

        rootCommit =
                Commit.createRoot(rootCommitId, recipeId, ownerId, "Initial commit", initialSnapshot, Instant.now());
        mainBranch = Branch.create(mainBranchId, recipeId, BranchName.MAIN, rootCommit, Instant.now());

        publicRecipe = Recipe.builder()
                .id(recipeId)
                .ownerId(ownerId)
                .name("Carbonara")
                .slug(recipeSlug)
                .description("Authentic Roman Carbonara")
                .visibility(RecipeVisibility.PUBLIC)
                .defaultBranchId(mainBranchId)
                .createdAt(Instant.now())
                .build();

        privateRecipe = publicRecipe.withVisibility(RecipeVisibility.PRIVATE);
    }

    private RecipeSnapshot createSnapshot(int guancialeGrams) {
        RecipeIngredient ingredient = RecipeIngredient.builder()
                .slug(IngredientSlug.of("guanciale"))
                .name("Guanciale")
                .quantity(Quantity.of(String.valueOf(guancialeGrams), Unit.GRAM))
                .build();
        CookingStep step = CookingStep.builder()
                .id(StepId.of("step-1"))
                .stepNumber(1)
                .instruction("Brown guanciale gently.")
                .durationSeconds(400)
                .build();
        CookingMetadata metadata = CookingMetadata.builder()
                .servings(4)
                .prepTimeMinutes(10)
                .cookTimeMinutes(15)
                .difficulty(Difficulty.MEDIUM)
                .build();
        return new RecipeSnapshot(List.of(ingredient), List.of(step), metadata);
    }

    @Test
    @DisplayName("should create commit successfully when valid new snapshot provided")
    void shouldCreateCommitSuccessfullyWhenNewSnapshotProvided() {
        when(getUserProfilePort.getByHandle(ownerHandleStr)).thenReturn(ownerUser);
        when(recipeRepository.findByOwnerIdAndSlug(ownerId, recipeSlug)).thenReturn(Optional.of(publicRecipe));
        when(branchRepository.findByRecipeIdAndName(recipeId, BranchName.MAIN)).thenReturn(Optional.of(mainBranch));
        when(commitRepository.findById(rootCommitId)).thenReturn(Optional.of(rootCommit));
        when(commitRepository.findByRecipeIdAndHash(eq(recipeId), any(CommitHash.class)))
                .thenReturn(Optional.empty());
        when(commitRepository.saveChild(any(Commit.class))).thenAnswer(i -> i.getArgument(0));
        when(branchRepository.updateHeadCas(eq(mainBranch), eq(rootCommitId), any(UUID.class)))
                .thenAnswer(i ->
                        mainBranch.toBuilder().headCommitId(i.getArgument(2)).build());

        CreateCommitCommand command = new CreateCommitCommand(
                ownerHandleStr, recipeSlugStr, ownerId, "main", rootCommitId, "Increase guanciale", modifiedSnapshot);

        CommitResult result = service.createCommit(command);

        assertThat(result).isNotNull();
        assertThat(result.commit()).isNotNull();
        assertThat(result.commit().getParentId()).isEqualTo(rootCommitId);
        assertThat(result.commit().getMessage()).isEqualTo("Increase guanciale");
        assertThat(result.reusedExistingCommit()).isFalse();
        assertThat(result.updatedBranch().getHeadCommitId())
                .isEqualTo(result.commit().getId());

        ArgumentCaptor<Commit> captor = ArgumentCaptor.forClass(Commit.class);
        verify(commitRepository).saveChild(captor.capture());
        assertThat(captor.getValue().getSnapshot()).isEqualTo(modifiedSnapshot);
        verify(branchRepository)
                .updateHeadCas(mainBranch, rootCommitId, result.commit().getId());
    }

    @Test
    @DisplayName("should reuse existing commit when hash already exists in recipe")
    void shouldReuseExistingCommitWhenHashAlreadyExistsInRecipe() {
        when(getUserProfilePort.getByHandle(ownerHandleStr)).thenReturn(ownerUser);
        when(recipeRepository.findByOwnerIdAndSlug(ownerId, recipeSlug)).thenReturn(Optional.of(publicRecipe));
        when(branchRepository.findByRecipeIdAndName(recipeId, BranchName.MAIN)).thenReturn(Optional.of(mainBranch));
        when(commitRepository.findById(rootCommitId)).thenReturn(Optional.of(rootCommit));

        Commit candidate = Commit.createChild(
                UUID.randomUUID(),
                recipeId,
                ownerId,
                rootCommit,
                "Earlier commit message",
                modifiedSnapshot,
                Instant.now());
        when(commitRepository.findByRecipeIdAndHash(eq(recipeId), eq(candidate.getHash())))
                .thenReturn(Optional.of(candidate));
        when(branchRepository.updateHeadCas(eq(mainBranch), eq(rootCommitId), eq(candidate.getId())))
                .thenReturn(
                        mainBranch.toBuilder().headCommitId(candidate.getId()).build());

        CreateCommitCommand command = new CreateCommitCommand(
                ownerHandleStr,
                recipeSlugStr,
                ownerId,
                "main",
                rootCommitId,
                "Different message but same snapshot",
                modifiedSnapshot);

        CommitResult result = service.createCommit(command);

        assertThat(result.commit().getId()).isEqualTo(candidate.getId());
        assertThat(result.reusedExistingCommit()).isTrue();
        assertThat(result.updatedBranch().getHeadCommitId()).isEqualTo(candidate.getId());

        verify(commitRepository, never()).saveChild(any());
        verify(branchRepository).updateHeadCas(mainBranch, rootCommitId, candidate.getId());
    }

    @Test
    @DisplayName("should throw InvalidCommitException when snapshot is unchanged")
    void shouldThrowInvalidCommitWhenSnapshotIsUnchanged() {
        when(getUserProfilePort.getByHandle(ownerHandleStr)).thenReturn(ownerUser);
        when(recipeRepository.findByOwnerIdAndSlug(ownerId, recipeSlug)).thenReturn(Optional.of(publicRecipe));
        when(branchRepository.findByRecipeIdAndName(recipeId, BranchName.MAIN)).thenReturn(Optional.of(mainBranch));
        when(commitRepository.findById(rootCommitId)).thenReturn(Optional.of(rootCommit));

        CreateCommitCommand command = new CreateCommitCommand(
                ownerHandleStr, recipeSlugStr, ownerId, "main", rootCommitId, "No-op commit", initialSnapshot);

        assertThatThrownBy(() -> service.createCommit(command))
                .isInstanceOf(InvalidCommitException.class)
                .hasMessageContaining("unchanged recipe snapshot");

        verify(commitRepository, never()).saveChild(any());
        verify(branchRepository, never()).updateHeadCas(any(), any(), any());
    }

    @Test
    @DisplayName("should throw NonFastForwardException when expectedHead does not match branch head")
    void shouldThrowNonFastForwardWhenExpectedHeadDoesNotMatch() {
        when(getUserProfilePort.getByHandle(ownerHandleStr)).thenReturn(ownerUser);
        when(recipeRepository.findByOwnerIdAndSlug(ownerId, recipeSlug)).thenReturn(Optional.of(publicRecipe));
        when(branchRepository.findByRecipeIdAndName(recipeId, BranchName.MAIN)).thenReturn(Optional.of(mainBranch));

        UUID staleExpectedHeadId = UUID.randomUUID();
        CreateCommitCommand command = new CreateCommitCommand(
                ownerHandleStr, recipeSlugStr, ownerId, "main", staleExpectedHeadId, "Stale commit", modifiedSnapshot);

        assertThatThrownBy(() -> service.createCommit(command))
                .isInstanceOf(NonFastForwardException.class)
                .hasMessageContaining("Branch head has moved");

        verify(commitRepository, never()).findById(any());
        verify(commitRepository, never()).saveChild(any());
    }

    @Test
    @DisplayName("should throw RecipeAccessDeniedException when author is not recipe owner")
    void shouldThrowRecipeAccessDeniedWhenAuthorIsNotRecipeOwner() {
        when(getUserProfilePort.getByHandle(ownerHandleStr)).thenReturn(ownerUser);
        when(recipeRepository.findByOwnerIdAndSlug(ownerId, recipeSlug)).thenReturn(Optional.of(publicRecipe));

        CreateCommitCommand command = new CreateCommitCommand(
                ownerHandleStr,
                recipeSlugStr,
                otherUserId,
                "main",
                rootCommitId,
                "Unauthorized commit",
                modifiedSnapshot);

        assertThatThrownBy(() -> service.createCommit(command))
                .isInstanceOf(RecipeAccessDeniedException.class)
                .hasMessageContaining("owner");

        verify(branchRepository, never()).findByRecipeIdAndName(any(), any());
        verify(commitRepository, never()).saveChild(any());
    }

    @Test
    @DisplayName("should throw RecipeNotFoundException when recipe or owner does not exist")
    void shouldThrowRecipeNotFoundWhenRecipeOrOwnerDoesNotExist() {
        when(getUserProfilePort.getByHandle("nonexistent")).thenThrow(new UserNotFoundException("User not found"));

        CreateCommitCommand command = new CreateCommitCommand(
                "nonexistent", recipeSlugStr, ownerId, "main", rootCommitId, "Commit", modifiedSnapshot);

        assertThatThrownBy(() -> service.createCommit(command)).isInstanceOf(RecipeNotFoundException.class);
    }

    @Test
    @DisplayName("should throw BranchNotFoundException when target branch does not exist")
    void shouldThrowBranchNotFoundWhenBranchDoesNotExist() {
        when(getUserProfilePort.getByHandle(ownerHandleStr)).thenReturn(ownerUser);
        when(recipeRepository.findByOwnerIdAndSlug(ownerId, recipeSlug)).thenReturn(Optional.of(publicRecipe));
        when(branchRepository.findByRecipeIdAndName(recipeId, BranchName.of("feature")))
                .thenReturn(Optional.empty());

        CreateCommitCommand command = new CreateCommitCommand(
                ownerHandleStr, recipeSlugStr, ownerId, "feature", rootCommitId, "Commit", modifiedSnapshot);

        assertThatThrownBy(() -> service.createCommit(command))
                .isInstanceOf(BranchNotFoundException.class)
                .hasMessageContaining("Branch not found");
    }

    @Test
    @DisplayName("should get commit by 64-character hex hash")
    void shouldGetCommitBy64CharHash() {
        when(getUserProfilePort.getByHandle(ownerHandleStr)).thenReturn(ownerUser);
        when(recipeRepository.findByOwnerIdAndSlug(ownerId, recipeSlug)).thenReturn(Optional.of(publicRecipe));
        when(commitRepository.findByRecipeIdAndHash(recipeId, rootCommit.getHash()))
                .thenReturn(Optional.of(rootCommit));

        CommitView view = service.getCommit(
                ownerHandleStr, recipeSlugStr, rootCommit.getHash().getValue(), otherUserId);

        assertThat(view).isNotNull();
        assertThat(view.commit()).isEqualTo(rootCommit);
        assertThat(view.authorHandle()).isEqualTo(ownerHandleStr);
    }

    @Test
    @DisplayName("should get commit by UUID")
    void shouldGetCommitByUuid() {
        when(getUserProfilePort.getByHandle(ownerHandleStr)).thenReturn(ownerUser);
        when(recipeRepository.findByOwnerIdAndSlug(ownerId, recipeSlug)).thenReturn(Optional.of(publicRecipe));
        when(commitRepository.findById(rootCommitId)).thenReturn(Optional.of(rootCommit));

        CommitView view = service.getCommit(ownerHandleStr, recipeSlugStr, rootCommitId.toString(), otherUserId);

        assertThat(view).isNotNull();
        assertThat(view.commit()).isEqualTo(rootCommit);
    }

    @Test
    @DisplayName("should get commit by branch name ref")
    void shouldGetCommitByBranchNameRef() {
        when(getUserProfilePort.getByHandle(ownerHandleStr)).thenReturn(ownerUser);
        when(recipeRepository.findByOwnerIdAndSlug(ownerId, recipeSlug)).thenReturn(Optional.of(publicRecipe));
        when(branchRepository.findByRecipeIdAndName(recipeId, BranchName.MAIN)).thenReturn(Optional.of(mainBranch));
        when(commitRepository.findById(rootCommitId)).thenReturn(Optional.of(rootCommit));

        CommitView view = service.getCommit(ownerHandleStr, recipeSlugStr, "main", otherUserId);

        assertThat(view).isNotNull();
        assertThat(view.commit()).isEqualTo(rootCommit);
        assertThat(view.authorHandle()).isEqualTo(ownerHandleStr);
    }

    @Test
    @DisplayName("should throw CommitNotFoundException when ref is invalid or not found")
    void shouldThrowCommitNotFoundWhenRefIsNeitherValidHashNorFound() {
        when(getUserProfilePort.getByHandle(ownerHandleStr)).thenReturn(ownerUser);
        when(recipeRepository.findByOwnerIdAndSlug(ownerId, recipeSlug)).thenReturn(Optional.of(publicRecipe));

        assertThatThrownBy(() -> service.getCommit(ownerHandleStr, recipeSlugStr, "invalid-commit-ref", otherUserId))
                .isInstanceOf(CommitNotFoundException.class);
    }

    @Test
    @DisplayName("should throw RecipeAccessDeniedException when getting commit of private recipe as non-owner")
    void shouldThrowRecipeAccessDeniedWhenGettingCommitOfPrivateRecipeAsNonOwner() {
        when(getUserProfilePort.getByHandle(ownerHandleStr)).thenReturn(ownerUser);
        when(recipeRepository.findByOwnerIdAndSlug(ownerId, recipeSlug)).thenReturn(Optional.of(privateRecipe));

        assertThatThrownBy(() -> service.getCommit(ownerHandleStr, recipeSlugStr, rootCommitId.toString(), otherUserId))
                .isInstanceOf(RecipeAccessDeniedException.class)
                .hasMessageContaining("private recipe");

        verify(commitRepository, never()).findById(any());
    }

    @Test
    @DisplayName("should get first-parent history paginated")
    void shouldGetFirstParentHistoryPaginated() {
        when(getUserProfilePort.getByHandle(ownerHandleStr)).thenReturn(ownerUser);
        when(recipeRepository.findByOwnerIdAndSlug(ownerId, recipeSlug)).thenReturn(Optional.of(publicRecipe));
        when(branchRepository.findById(mainBranchId)).thenReturn(Optional.of(mainBranch));
        when(branchRepository.findAllByRecipeId(recipeId)).thenReturn(List.of(mainBranch));

        Commit c2 = Commit.createChild(
                UUID.randomUUID(), recipeId, ownerId, rootCommit, "Commit 2", modifiedSnapshot, Instant.now());
        when(commitRepository.findFirstParentHistory(recipeId, rootCommitId, 0, 3))
                .thenReturn(List.of(c2, rootCommit));

        HistoryQuery query = new HistoryQuery(ownerHandleStr, recipeSlugStr, otherUserId, null, true, null, 2);
        CommitHistoryPage page = service.getHistory(query);

        assertThat(page.items()).hasSize(2);
        assertThat(page.hasMore()).isFalse();
        assertThat(page.nextCursor()).isNull();
        assertThat(page.branches()).containsExactly(mainBranch);
    }

    @Test
    @DisplayName("should get full DAG history paginated")
    void shouldGetFullDagHistoryPaginated() {
        when(getUserProfilePort.getByHandle(ownerHandleStr)).thenReturn(ownerUser);
        when(recipeRepository.findByOwnerIdAndSlug(ownerId, recipeSlug)).thenReturn(Optional.of(publicRecipe));
        when(branchRepository.findById(mainBranchId)).thenReturn(Optional.of(mainBranch));
        when(branchRepository.findAllByRecipeId(recipeId)).thenReturn(List.of(mainBranch));

        Commit c2 = Commit.createChild(
                UUID.randomUUID(), recipeId, ownerId, rootCommit, "Commit 2", modifiedSnapshot, Instant.now());
        when(commitRepository.findAllByRecipeId(recipeId)).thenReturn(List.of(rootCommit, c2));

        Branch mainAtC2 = mainBranch.toBuilder().headCommitId(c2.getId()).build();
        when(branchRepository.findById(mainBranchId)).thenReturn(Optional.of(mainAtC2));

        HistoryQuery query = new HistoryQuery(ownerHandleStr, recipeSlugStr, otherUserId, null, false, null, 1);
        CommitHistoryPage page = service.getHistory(query);

        assertThat(page.items()).hasSize(1);
        assertThat(page.items().get(0).commit().getId()).isEqualTo(c2.getId());
        assertThat(page.hasMore()).isTrue();
        assertThat(page.nextCursor()).isNotNull();
    }
}
