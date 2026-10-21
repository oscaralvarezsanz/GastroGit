package com.gastrogit.versioning.domain.model;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.gastrogit.kitchen.domain.model.CookingMetadata;
import com.gastrogit.kitchen.domain.model.CookingStep;
import com.gastrogit.kitchen.domain.model.Difficulty;
import com.gastrogit.kitchen.domain.model.Quantity;
import com.gastrogit.kitchen.domain.model.RecipeIngredient;
import com.gastrogit.kitchen.domain.model.RecipeSnapshot;
import com.gastrogit.kitchen.domain.model.StepId;
import com.gastrogit.kitchen.domain.model.Unit;
import com.gastrogit.versioning.domain.exception.InvalidBranchException;
import com.gastrogit.versioning.domain.exception.NonFastForwardException;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;

class BranchTest {

    private static final UUID RECIPE_ID = UUID.fromString("00000000-0000-0000-0000-000000000001");
    private static final UUID OTHER_RECIPE_ID = UUID.fromString("00000000-0000-0000-0000-000000000099");
    private static final UUID AUTHOR_ID = UUID.fromString("00000000-0000-0000-0000-000000000002");
    private static final UUID BRANCH_ID = UUID.fromString("00000000-0000-0000-0000-000000000010");
    private static final UUID OTHER_BRANCH_ID = UUID.fromString("00000000-0000-0000-0000-000000000020");
    private static final UUID COMMIT_ID_1 = UUID.fromString("00000000-0000-0000-0000-000000000011");
    private static final UUID COMMIT_ID_2 = UUID.fromString("00000000-0000-0000-0000-000000000012");
    private static final UUID COMMIT_ID_3 = UUID.fromString("00000000-0000-0000-0000-000000000013");
    private static final Instant NOW = Instant.parse("2026-10-21T18:00:00Z");

    private Commit c1;
    private Commit c2;
    private Commit c3;
    private Commit otherRecipeCommit;

    @BeforeEach
    void setUp() {
        RecipeIngredient spaghetti = RecipeIngredient.builder()
                .name("Spaghetti")
                .quantity(Quantity.of(320, Unit.GRAM))
                .anchor(true)
                .build();
        RecipeIngredient guanciale = RecipeIngredient.builder()
                .name("Guanciale")
                .quantity(Quantity.of(100, Unit.GRAM))
                .build();
        RecipeIngredient pepper = RecipeIngredient.builder()
                .name("Black Pepper")
                .quantity(Quantity.of(5, Unit.GRAM))
                .build();

        CookingStep step = CookingStep.builder()
                .id(StepId.of("step-1"))
                .stepNumber(1)
                .instruction("Boil pasta in salted water.")
                .build();

        CookingMetadata metadata = CookingMetadata.builder()
                .servings(4)
                .prepTimeMinutes(10)
                .cookTimeMinutes(15)
                .difficulty(Difficulty.EASY)
                .build();

        RecipeSnapshot snapshot1 = RecipeSnapshot.builder()
                .ingredients(List.of(spaghetti))
                .steps(List.of(step))
                .metadata(metadata)
                .build();

        RecipeSnapshot snapshot2 =
                snapshot1.toBuilder().ingredients(List.of(spaghetti, guanciale)).build();

        RecipeSnapshot snapshot3 = snapshot2.toBuilder()
                .ingredients(List.of(spaghetti, guanciale, pepper))
                .build();

        c1 = Commit.createRoot(COMMIT_ID_1, RECIPE_ID, AUTHOR_ID, "initial commit", snapshot1, NOW);
        c2 = Commit.createChild(COMMIT_ID_2, RECIPE_ID, AUTHOR_ID, c1, "add guanciale", snapshot2, NOW.plusSeconds(60));
        c3 = Commit.createChild(COMMIT_ID_3, RECIPE_ID, AUTHOR_ID, c2, "add pepper", snapshot3, NOW.plusSeconds(120));

        otherRecipeCommit = Commit.createRoot(
                UUID.fromString("00000000-0000-0000-0000-000000000091"),
                OTHER_RECIPE_ID,
                AUTHOR_ID,
                "other recipe root",
                snapshot1,
                NOW);
    }

    private Recipe createRecipe(UUID branchId) {
        return Recipe.builder()
                .id(RECIPE_ID)
                .ownerId(AUTHOR_ID)
                .name("Carbonara Clásica")
                .visibility(RecipeVisibility.PUBLIC)
                .defaultBranchId(branchId)
                .createdAt(NOW)
                .build();
    }

    @Nested
    @DisplayName("Branch Creation from Commit")
    class CreationTests {

        @Test
        @DisplayName("Creating main on c1 sets headCommitId to c1.getId()")
        void creatingMainOnC1SetsHeadCommitId() {
            Branch branch = Branch.create(BRANCH_ID, RECIPE_ID, BranchName.MAIN, c1, NOW);

            assertThat(branch.getId()).isEqualTo(BRANCH_ID);
            assertThat(branch.getRecipeId()).isEqualTo(RECIPE_ID);
            assertThat(branch.getName()).isEqualTo(BranchName.MAIN);
            assertThat(branch.getHeadCommitId()).isEqualTo(c1.getId());
            assertThat(branch.getCreatedAt()).isEqualTo(NOW);
        }

        @Test
        @DisplayName("Creating feature branch from c1 succeeds")
        void creatingFeatureBranchFromC1Succeeds() {
            BranchName featureName = BranchName.of("exp/more-pepper");
            Branch branch = Branch.create(BRANCH_ID, RECIPE_ID, featureName, c1, NOW);

            assertThat(branch.getName()).isEqualTo(featureName);
            assertThat(branch.getHeadCommitId()).isEqualTo(c1.getId());
        }

        @Test
        @DisplayName("Creating branch from commit of different recipe throws InvalidBranchException")
        void creatingBranchFromDifferentRecipeCommitThrows() {
            assertThatThrownBy(() -> Branch.create(BRANCH_ID, RECIPE_ID, BranchName.MAIN, otherRecipeCommit, NOW))
                    .isInstanceOf(InvalidBranchException.class)
                    .hasMessage("Start commit belongs to a different recipe");
        }

        @Test
        @DisplayName("Creating branch with null start commit throws InvalidBranchException")
        void creatingBranchWithNullStartCommitThrows() {
            assertThatThrownBy(() -> Branch.create(BRANCH_ID, RECIPE_ID, BranchName.MAIN, null, NOW))
                    .isInstanceOf(InvalidBranchException.class)
                    .hasMessage("Start commit must not be null");
        }
    }

    @Nested
    @DisplayName("Fast-Forward Head Advancement")
    class AdvanceHeadTests {

        @Test
        @DisplayName("Advancing main from c1 to child c2 updates headCommitId")
        void advancingMainFromC1ToChildC2Succeeds() {
            Branch branch = Branch.create(BRANCH_ID, RECIPE_ID, BranchName.MAIN, c1, NOW);

            Branch advanced = branch.advanceHead(c1.getId(), c2);

            assertThat(advanced.getHeadCommitId()).isEqualTo(c2.getId());
            assertThat(advanced.getId()).isEqualTo(branch.getId());
            assertThat(advanced.getRecipeId()).isEqualTo(branch.getRecipeId());
            assertThat(advanced.getName()).isEqualTo(branch.getName());
            assertThat(advanced.getCreatedAt()).isEqualTo(branch.getCreatedAt());

            // Immutability: original branch remains unchanged
            assertThat(branch.getHeadCommitId()).isEqualTo(c1.getId());
        }

        @Test
        @DisplayName("Advancing throws InvalidBranchException if expectedHeadCommitId is null")
        void advancingWithNullExpectedHeadThrows() {
            Branch branch = Branch.create(BRANCH_ID, RECIPE_ID, BranchName.MAIN, c1, NOW);

            assertThatThrownBy(() -> branch.advanceHead(null, c2))
                    .isInstanceOf(InvalidBranchException.class)
                    .hasMessage("Expected head commit id must not be null");
        }

        @Test
        @DisplayName("Advancing throws InvalidBranchException if newHeadCommit is null")
        void advancingWithNullNewHeadCommitThrows() {
            Branch branch = Branch.create(BRANCH_ID, RECIPE_ID, BranchName.MAIN, c1, NOW);

            assertThatThrownBy(() -> branch.advanceHead(c1.getId(), null))
                    .isInstanceOf(InvalidBranchException.class)
                    .hasMessage("New head commit must not be null");
        }

        @Test
        @DisplayName("Advancing throws InvalidBranchException if newHeadCommit belongs to different recipe")
        void advancingWithDifferentRecipeCommitThrows() {
            Branch branch = Branch.create(BRANCH_ID, RECIPE_ID, BranchName.MAIN, c1, NOW);

            assertThatThrownBy(() -> branch.advanceHead(c1.getId(), otherRecipeCommit))
                    .isInstanceOf(InvalidBranchException.class)
                    .hasMessage("New head commit belongs to a different recipe");
        }
    }

    @Nested
    @DisplayName("NonFastForwardException Cases")
    class NonFastForwardTests {

        @Test
        @DisplayName("Stale expectedHeadCommitId throws NonFastForwardException")
        void staleExpectedHeadCommitIdThrows() {
            Branch branch = Branch.create(BRANCH_ID, RECIPE_ID, BranchName.MAIN, c1, NOW)
                    .advanceHead(c1.getId(), c2);
            assertThat(branch.getHeadCommitId()).isEqualTo(c2.getId());

            // Caller still thinks head is c1.getId()
            assertThatThrownBy(() -> branch.advanceHead(c1.getId(), c3))
                    .isInstanceOf(NonFastForwardException.class)
                    .hasMessage("Branch head has moved: expected " + c1.getId() + " but current head is " + c2.getId());
        }

        @Test
        @DisplayName("Target commit whose parentId is not current head throws NonFastForwardException")
        void targetCommitNotDirectChildThrows() {
            Branch branch = Branch.create(BRANCH_ID, RECIPE_ID, BranchName.MAIN, c1, NOW);

            // c3's parent is c2, but branch is currently at c1
            assertThatThrownBy(() -> branch.advanceHead(c1.getId(), c3))
                    .isInstanceOf(NonFastForwardException.class)
                    .hasMessage("Commit " + c3.getId() + " is not a direct fast-forward child of current head "
                            + c1.getId());
        }

        @Test
        @DisplayName("Advancing with root commit (parentId is null) throws NonFastForwardException")
        void targetCommitRootCommitThrows() {
            Branch branch = Branch.create(BRANCH_ID, RECIPE_ID, BranchName.MAIN, c1, NOW)
                    .advanceHead(c1.getId(), c2);

            // c1 is a root commit (parentId == null), current head is c2
            assertThatThrownBy(() -> branch.advanceHead(c2.getId(), c1))
                    .isInstanceOf(NonFastForwardException.class)
                    .hasMessage("Commit " + c1.getId() + " is not a direct fast-forward child of current head "
                            + c2.getId());
        }
    }

    @Nested
    @DisplayName("Default Branch Deletion Guard")
    class DeletionGuardTests {

        @Test
        @DisplayName("Succeeds for non-default branch")
        void succeedsForNonDefaultBranch() {
            Recipe recipe = createRecipe(BRANCH_ID);
            Branch nonDefaultBranch = Branch.builder()
                    .id(OTHER_BRANCH_ID)
                    .recipeId(RECIPE_ID)
                    .name(BranchName.of("exp/more-pepper"))
                    .headCommitId(c1.getId())
                    .createdAt(NOW)
                    .build();

            // Should not throw
            nonDefaultBranch.ensureCanBeDeleted(recipe);
        }

        @Test
        @DisplayName("Throws InvalidBranchException when deleting default branch")
        void throwsWhenDeletingDefaultBranch() {
            Recipe recipe = createRecipe(BRANCH_ID);
            Branch defaultBranch = Branch.builder()
                    .id(BRANCH_ID)
                    .recipeId(RECIPE_ID)
                    .name(BranchName.MAIN)
                    .headCommitId(c1.getId())
                    .createdAt(NOW)
                    .build();

            assertThatThrownBy(() -> defaultBranch.ensureCanBeDeleted(recipe))
                    .isInstanceOf(InvalidBranchException.class)
                    .hasMessage("Cannot delete the default branch of a recipe");
        }

        @Test
        @DisplayName("Throws InvalidBranchException when recipe is null")
        void throwsWhenRecipeIsNull() {
            Branch branch = Branch.create(BRANCH_ID, RECIPE_ID, BranchName.MAIN, c1, NOW);

            assertThatThrownBy(() -> branch.ensureCanBeDeleted(null))
                    .isInstanceOf(InvalidBranchException.class)
                    .hasMessage("Recipe must not be null");
        }

        @Test
        @DisplayName("Throws InvalidBranchException when branch belongs to different recipe")
        void throwsWhenBranchBelongsToDifferentRecipe() {
            Recipe otherRecipe = Recipe.builder()
                    .id(OTHER_RECIPE_ID)
                    .ownerId(AUTHOR_ID)
                    .name("Other Recipe")
                    .visibility(RecipeVisibility.PUBLIC)
                    .defaultBranchId(OTHER_BRANCH_ID)
                    .createdAt(NOW)
                    .build();

            Branch branch = Branch.create(BRANCH_ID, RECIPE_ID, BranchName.MAIN, c1, NOW);

            assertThatThrownBy(() -> branch.ensureCanBeDeleted(otherRecipe))
                    .isInstanceOf(InvalidBranchException.class)
                    .hasMessage("Branch does not belong to the given recipe");
        }
    }

    @Nested
    @DisplayName("Validation & Required Fields")
    class ValidationTests {

        @Test
        @DisplayName("Rejects null id")
        void rejectsNullId() {
            assertThatThrownBy(() -> Branch.builder()
                            .id(null)
                            .recipeId(RECIPE_ID)
                            .name(BranchName.MAIN)
                            .headCommitId(c1.getId())
                            .createdAt(NOW)
                            .build())
                    .isInstanceOf(InvalidBranchException.class)
                    .hasMessage("Branch id must not be null");
        }

        @Test
        @DisplayName("Rejects null recipeId")
        void rejectsNullRecipeId() {
            assertThatThrownBy(() -> Branch.builder()
                            .id(BRANCH_ID)
                            .recipeId(null)
                            .name(BranchName.MAIN)
                            .headCommitId(c1.getId())
                            .createdAt(NOW)
                            .build())
                    .isInstanceOf(InvalidBranchException.class)
                    .hasMessage("Branch recipeId must not be null");
        }

        @Test
        @DisplayName("Rejects null name")
        void rejectsNullName() {
            assertThatThrownBy(() -> Branch.builder()
                            .id(BRANCH_ID)
                            .recipeId(RECIPE_ID)
                            .name(null)
                            .headCommitId(c1.getId())
                            .createdAt(NOW)
                            .build())
                    .isInstanceOf(InvalidBranchException.class)
                    .hasMessage("Branch name must not be null");
        }

        @Test
        @DisplayName("Rejects null headCommitId")
        void rejectsNullHeadCommitId() {
            assertThatThrownBy(() -> Branch.builder()
                            .id(BRANCH_ID)
                            .recipeId(RECIPE_ID)
                            .name(BranchName.MAIN)
                            .headCommitId(null)
                            .createdAt(NOW)
                            .build())
                    .isInstanceOf(InvalidBranchException.class)
                    .hasMessage("Branch headCommitId must not be null");
        }

        @Test
        @DisplayName("Rejects null createdAt")
        void rejectsNullCreatedAt() {
            assertThatThrownBy(() -> Branch.builder()
                            .id(BRANCH_ID)
                            .recipeId(RECIPE_ID)
                            .name(BranchName.MAIN)
                            .headCommitId(c1.getId())
                            .createdAt(null)
                            .build())
                    .isInstanceOf(InvalidBranchException.class)
                    .hasMessage("Branch createdAt must not be null");
        }
    }
}
