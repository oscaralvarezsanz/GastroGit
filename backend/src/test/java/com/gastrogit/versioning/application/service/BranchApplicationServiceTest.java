package com.gastrogit.versioning.application.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.gastrogit.identity.application.port.in.GetUserProfilePort;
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
import com.gastrogit.versioning.application.port.out.BranchRepository;
import com.gastrogit.versioning.application.port.out.CommitRepository;
import com.gastrogit.versioning.application.port.out.RecipeRepository;
import com.gastrogit.versioning.domain.exception.BranchNotFoundException;
import com.gastrogit.versioning.domain.exception.CommitNotFoundException;
import com.gastrogit.versioning.domain.exception.DuplicateBranchException;
import com.gastrogit.versioning.domain.exception.InvalidBranchException;
import com.gastrogit.versioning.domain.exception.RecipeAccessDeniedException;
import com.gastrogit.versioning.domain.model.Branch;
import com.gastrogit.versioning.domain.model.BranchName;
import com.gastrogit.versioning.domain.model.Commit;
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

class BranchApplicationServiceTest {

    private final RecipeRepository recipeRepository = mock(RecipeRepository.class);
    private final BranchRepository branchRepository = mock(BranchRepository.class);
    private final CommitRepository commitRepository = mock(CommitRepository.class);
    private final GetUserProfilePort getUserProfilePort = mock(GetUserProfilePort.class);

    private final BranchApplicationService service =
            new BranchApplicationService(recipeRepository, branchRepository, commitRepository, getUserProfilePort);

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

        CookingMetadata metadata = CookingMetadata.builder()
                .servings(4)
                .prepTimeMinutes(10)
                .cookTimeMinutes(15)
                .difficulty(Difficulty.MEDIUM)
                .build();
        RecipeIngredient ingredient = RecipeIngredient.builder()
                .slug(IngredientSlug.of("guanciale"))
                .name("Guanciale")
                .quantity(Quantity.of("100", Unit.GRAM))
                .build();
        CookingStep step = CookingStep.builder()
                .id(StepId.of("step-1"))
                .stepNumber(1)
                .instruction("Brown gently.")
                .durationSeconds(300)
                .build();
        RecipeSnapshot snapshot = new RecipeSnapshot(List.of(ingredient), List.of(step), metadata);
        rootCommit = Commit.createRoot(rootCommitId, recipeId, ownerId, "Initial commit", snapshot, Instant.now());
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

    @Test
    @DisplayName("should create branch successfully with hierarchical name")
    void shouldCreateBranchSuccessfully() {
        when(getUserProfilePort.getByHandle(ownerHandleStr)).thenReturn(ownerUser);
        when(recipeRepository.findByOwnerIdAndSlug(ownerId, recipeSlug)).thenReturn(Optional.of(publicRecipe));
        when(branchRepository.findByRecipeIdAndName(recipeId, BranchName.of("exp/more-pepper")))
                .thenReturn(Optional.empty());
        when(commitRepository.findById(rootCommitId)).thenReturn(Optional.of(rootCommit));
        when(branchRepository.save(any(Branch.class))).thenAnswer(i -> i.getArgument(0));

        Branch branch = service.createBranch(ownerHandleStr, recipeSlugStr, ownerId, "exp/more-pepper", rootCommitId);

        assertThat(branch).isNotNull();
        assertThat(branch.getName().getValue()).isEqualTo("exp/more-pepper");
        assertThat(branch.getHeadCommitId()).isEqualTo(rootCommitId);
        assertThat(branch.getRecipeId()).isEqualTo(recipeId);

        ArgumentCaptor<Branch> captor = ArgumentCaptor.forClass(Branch.class);
        verify(branchRepository).save(captor.capture());
        assertThat(captor.getValue().getName().getValue()).isEqualTo("exp/more-pepper");
    }

    @Test
    @DisplayName("should throw DuplicateBranchException when branch name already exists")
    void shouldThrowDuplicateBranchWhenBranchNameAlreadyExists() {
        when(getUserProfilePort.getByHandle(ownerHandleStr)).thenReturn(ownerUser);
        when(recipeRepository.findByOwnerIdAndSlug(ownerId, recipeSlug)).thenReturn(Optional.of(publicRecipe));
        when(branchRepository.findByRecipeIdAndName(recipeId, BranchName.MAIN)).thenReturn(Optional.of(mainBranch));

        assertThatThrownBy(() -> service.createBranch(ownerHandleStr, recipeSlugStr, ownerId, "main", rootCommitId))
                .isInstanceOf(DuplicateBranchException.class)
                .hasMessageContaining("already exists");

        verify(branchRepository, never()).save(any());
    }

    @Test
    @DisplayName("should throw CommitNotFoundException when source commit does not exist")
    void shouldThrowCommitNotFoundWhenSourceCommitDoesNotExist() {
        UUID nonExistentCommitId = UUID.randomUUID();
        when(getUserProfilePort.getByHandle(ownerHandleStr)).thenReturn(ownerUser);
        when(recipeRepository.findByOwnerIdAndSlug(ownerId, recipeSlug)).thenReturn(Optional.of(publicRecipe));
        when(branchRepository.findByRecipeIdAndName(recipeId, BranchName.of("exp/pepper")))
                .thenReturn(Optional.empty());
        when(commitRepository.findById(nonExistentCommitId)).thenReturn(Optional.empty());

        assertThatThrownBy(() ->
                        service.createBranch(ownerHandleStr, recipeSlugStr, ownerId, "exp/pepper", nonExistentCommitId))
                .isInstanceOf(CommitNotFoundException.class)
                .hasMessageContaining("Source commit not found");

        verify(branchRepository, never()).save(any());
    }

    @Test
    @DisplayName("should throw RecipeAccessDeniedException when non-owner creates branch")
    void shouldThrowRecipeAccessDeniedWhenNonOwnerCreatesBranch() {
        when(getUserProfilePort.getByHandle(ownerHandleStr)).thenReturn(ownerUser);
        when(recipeRepository.findByOwnerIdAndSlug(ownerId, recipeSlug)).thenReturn(Optional.of(publicRecipe));

        assertThatThrownBy(() ->
                        service.createBranch(ownerHandleStr, recipeSlugStr, otherUserId, "exp/pepper", rootCommitId))
                .isInstanceOf(RecipeAccessDeniedException.class)
                .hasMessageContaining("owner");

        verify(branchRepository, never()).save(any());
    }

    @Test
    @DisplayName("should list branches successfully for public recipe")
    void shouldListBranchesSuccessfullyForPublicRecipe() {
        when(getUserProfilePort.getByHandle(ownerHandleStr)).thenReturn(ownerUser);
        when(recipeRepository.findByOwnerIdAndSlug(ownerId, recipeSlug)).thenReturn(Optional.of(publicRecipe));
        when(branchRepository.findAllByRecipeId(recipeId)).thenReturn(List.of(mainBranch));

        List<Branch> branches = service.listBranches(ownerHandleStr, recipeSlugStr, otherUserId);

        assertThat(branches).containsExactly(mainBranch);
    }

    @Test
    @DisplayName("should throw RecipeAccessDeniedException when non-owner lists branches of private recipe")
    void shouldThrowRecipeAccessDeniedWhenNonOwnerListsBranchesOfPrivateRecipe() {
        when(getUserProfilePort.getByHandle(ownerHandleStr)).thenReturn(ownerUser);
        when(recipeRepository.findByOwnerIdAndSlug(ownerId, recipeSlug)).thenReturn(Optional.of(privateRecipe));

        assertThatThrownBy(() -> service.listBranches(ownerHandleStr, recipeSlugStr, otherUserId))
                .isInstanceOf(RecipeAccessDeniedException.class)
                .hasMessageContaining("private recipe");

        verify(branchRepository, never()).findAllByRecipeId(any());
    }

    @Test
    @DisplayName("should delete non-default branch successfully")
    void shouldDeleteNonDefaultBranchSuccessfully() {
        Branch expBranch = Branch.builder()
                .id(UUID.randomUUID())
                .recipeId(recipeId)
                .name(BranchName.of("exp/guanciale"))
                .headCommitId(rootCommitId)
                .createdAt(Instant.now())
                .build();

        when(getUserProfilePort.getByHandle(ownerHandleStr)).thenReturn(ownerUser);
        when(recipeRepository.findByOwnerIdAndSlug(ownerId, recipeSlug)).thenReturn(Optional.of(publicRecipe));
        when(branchRepository.findByRecipeIdAndName(recipeId, BranchName.of("exp/guanciale")))
                .thenReturn(Optional.of(expBranch));

        service.deleteBranch(ownerHandleStr, recipeSlugStr, ownerId, "exp/guanciale");

        verify(branchRepository).deleteById(expBranch.getId());
    }

    @Test
    @DisplayName("should throw InvalidBranchException when attempting to delete default branch")
    void shouldThrowInvalidBranchWhenAttemptingToDeleteDefaultBranch() {
        when(getUserProfilePort.getByHandle(ownerHandleStr)).thenReturn(ownerUser);
        when(recipeRepository.findByOwnerIdAndSlug(ownerId, recipeSlug)).thenReturn(Optional.of(publicRecipe));
        when(branchRepository.findByRecipeIdAndName(recipeId, BranchName.MAIN)).thenReturn(Optional.of(mainBranch));

        assertThatThrownBy(() -> service.deleteBranch(ownerHandleStr, recipeSlugStr, ownerId, "main"))
                .isInstanceOf(InvalidBranchException.class)
                .hasMessageContaining("Cannot delete the default branch");

        verify(branchRepository, never()).deleteById(any());
    }

    @Test
    @DisplayName("should throw BranchNotFoundException when deleting non-existent branch")
    void shouldThrowBranchNotFoundWhenDeletingNonExistentBranch() {
        when(getUserProfilePort.getByHandle(ownerHandleStr)).thenReturn(ownerUser);
        when(recipeRepository.findByOwnerIdAndSlug(ownerId, recipeSlug)).thenReturn(Optional.of(publicRecipe));
        when(branchRepository.findByRecipeIdAndName(recipeId, BranchName.of("nonexistent")))
                .thenReturn(Optional.empty());

        assertThatThrownBy(() -> service.deleteBranch(ownerHandleStr, recipeSlugStr, ownerId, "nonexistent"))
                .isInstanceOf(BranchNotFoundException.class)
                .hasMessageContaining("Branch not found");

        verify(branchRepository, never()).deleteById(any());
    }

    @Test
    @DisplayName("should throw RecipeAccessDeniedException when non-owner deletes branch")
    void shouldThrowRecipeAccessDeniedWhenNonOwnerDeletesBranch() {
        when(getUserProfilePort.getByHandle(ownerHandleStr)).thenReturn(ownerUser);
        when(recipeRepository.findByOwnerIdAndSlug(ownerId, recipeSlug)).thenReturn(Optional.of(publicRecipe));

        assertThatThrownBy(() -> service.deleteBranch(ownerHandleStr, recipeSlugStr, otherUserId, "exp/guanciale"))
                .isInstanceOf(RecipeAccessDeniedException.class)
                .hasMessageContaining("owner");

        verify(branchRepository, never()).findByRecipeIdAndName(any(), any());
        verify(branchRepository, never()).deleteById(any());
    }
}
