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
import com.gastrogit.kitchen.domain.model.Temperature;
import com.gastrogit.kitchen.domain.model.Unit;
import com.gastrogit.versioning.domain.exception.InvalidCommitException;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.NullAndEmptySource;
import org.junit.jupiter.params.provider.ValueSource;

class CommitTest {

    private static final UUID RECIPE_ID = UUID.fromString("00000000-0000-0000-0000-000000000001");
    private static final UUID OTHER_RECIPE_ID = UUID.fromString("00000000-0000-0000-0000-000000000099");
    private static final UUID AUTHOR_ID = UUID.fromString("00000000-0000-0000-0000-000000000002");
    private static final UUID COMMIT_ID_1 = UUID.fromString("00000000-0000-0000-0000-000000000011");
    private static final UUID COMMIT_ID_2 = UUID.fromString("00000000-0000-0000-0000-000000000012");
    private static final UUID COMMIT_ID_3 = UUID.fromString("00000000-0000-0000-0000-000000000013");
    private static final UUID COMMIT_ID_EXP = UUID.fromString("00000000-0000-0000-0000-000000000014");
    private static final Instant NOW = Instant.parse("2026-10-21T18:00:00Z");

    private RecipeSnapshot carbonara100g;
    private RecipeSnapshot carbonara150g;
    private RecipeSnapshot carbonaraMorePepper;

    @BeforeEach
    void setUp() {
        RecipeIngredient spaghetti = RecipeIngredient.builder()
                .name("Spaghetti")
                .quantity(Quantity.of(320, Unit.GRAM))
                .anchor(true)
                .build();

        RecipeIngredient guanciale100 = RecipeIngredient.builder()
                .name("Guanciale")
                .quantity(Quantity.of(100, Unit.GRAM))
                .preparation("cut into strips")
                .build();

        RecipeIngredient guanciale150 = RecipeIngredient.builder()
                .name("Guanciale")
                .quantity(Quantity.of(150, Unit.GRAM))
                .preparation("cut into strips")
                .build();

        RecipeIngredient pecorino = RecipeIngredient.builder()
                .name("Pecorino Romano")
                .quantity(Quantity.of(50, Unit.GRAM))
                .preparation("finely grated")
                .build();

        RecipeIngredient eggYolk = RecipeIngredient.builder()
                .name("Egg Yolk")
                .quantity(Quantity.of(4, Unit.UNIT))
                .build();

        RecipeIngredient pepperStandard = RecipeIngredient.builder()
                .name("Black Pepper")
                .quantity(Quantity.toTaste())
                .preparation("coarsely ground")
                .build();

        RecipeIngredient pepperExtra = RecipeIngredient.builder()
                .name("Black Pepper")
                .quantity(Quantity.of(10, Unit.GRAM))
                .preparation("freshly cracked in large quantity")
                .build();

        CookingStep step1 = CookingStep.builder()
                .id(StepId.of("render-guanciale"))
                .stepNumber(1)
                .instruction("Crisp guanciale over medium-low heat")
                .durationSeconds(480)
                .build();

        CookingStep step2 = CookingStep.builder()
                .id(StepId.of("boil-pasta"))
                .stepNumber(2)
                .instruction("Boil spaghetti in salted water")
                .durationSeconds(540)
                .temperature(Temperature.celsius(100))
                .build();

        CookingMetadata metadata = CookingMetadata.builder()
                .servings(4)
                .prepTimeMinutes(10)
                .cookTimeMinutes(15)
                .difficulty(Difficulty.MEDIUM)
                .notes("Authentic Roman Carbonara")
                .build();

        carbonara100g = RecipeSnapshot.builder()
                .ingredients(List.of(spaghetti, guanciale100, pecorino, eggYolk, pepperStandard))
                .steps(List.of(step1, step2))
                .metadata(metadata)
                .build();

        carbonara150g = RecipeSnapshot.builder()
                .ingredients(List.of(spaghetti, guanciale150, pecorino, eggYolk, pepperStandard))
                .steps(List.of(step1, step2))
                .metadata(metadata)
                .build();

        carbonaraMorePepper = RecipeSnapshot.builder()
                .ingredients(List.of(spaghetti, guanciale150, pecorino, eggYolk, pepperExtra))
                .steps(List.of(step1, step2))
                .metadata(metadata)
                .build();
    }

    @Nested
    @DisplayName("Root & Child Commit Lifecycle")
    class RootAndChildLifecycle {

        @Test
        @DisplayName("Carbonara root and child commit creation and lineage properties")
        void carbonaraRootAndChildCommits() {
            Commit c1 = Commit.createRoot(
                    COMMIT_ID_1, RECIPE_ID, AUTHOR_ID, "Initial Carbonara with 100g guanciale", carbonara100g, NOW);

            assertThat(c1.getId()).isEqualTo(COMMIT_ID_1);
            assertThat(c1.getRecipeId()).isEqualTo(RECIPE_ID);
            assertThat(c1.getAuthorId()).isEqualTo(AUTHOR_ID);
            assertThat(c1.getParentId()).isNull();
            assertThat(c1.getMergeParentId()).isNull();
            assertThat(c1.isRoot()).isTrue();
            assertThat(c1.isMergeCommit()).isFalse();
            assertThat(c1.getMessage()).isEqualTo("Initial Carbonara with 100g guanciale");
            assertThat(c1.getSnapshot()).isEqualTo(carbonara100g);
            assertThat(c1.getCreatedAt()).isEqualTo(NOW);
            assertThat(c1.getHash()).isNotNull();

            Commit c2 = Commit.createChild(
                    COMMIT_ID_2,
                    RECIPE_ID,
                    AUTHOR_ID,
                    c1,
                    "Increase guanciale to 150g",
                    carbonara150g,
                    NOW.plusSeconds(3600));

            assertThat(c2.getId()).isEqualTo(COMMIT_ID_2);
            assertThat(c2.getRecipeId()).isEqualTo(RECIPE_ID);
            assertThat(c2.getAuthorId()).isEqualTo(AUTHOR_ID);
            assertThat(c2.getParentId()).isEqualTo(c1.getId());
            assertThat(c2.getMergeParentId()).isNull();
            assertThat(c2.isRoot()).isFalse();
            assertThat(c2.isMergeCommit()).isFalse();
            assertThat(c2.getMessage()).isEqualTo("Increase guanciale to 150g");
            assertThat(c2.getSnapshot()).isEqualTo(carbonara150g);
            assertThat(c2.getHash()).isNotNull();
            assertThat(c2.getHash()).isNotEqualTo(c1.getHash());
        }

        @Test
        @DisplayName("createChild rejects null parentCommit or null snapshot")
        void createChildRejectsNullParentOrSnapshot() {
            Commit c1 = Commit.createRoot(COMMIT_ID_1, RECIPE_ID, AUTHOR_ID, "Initial Carbonara", carbonara100g, NOW);

            assertThatThrownBy(() -> Commit.createChild(
                            COMMIT_ID_2, RECIPE_ID, AUTHOR_ID, null, "Child message", carbonara150g, NOW))
                    .isInstanceOf(InvalidCommitException.class)
                    .hasMessage("Parent commit must not be null for child commit");

            assertThatThrownBy(
                            () -> Commit.createChild(COMMIT_ID_2, RECIPE_ID, AUTHOR_ID, c1, "Child message", null, NOW))
                    .isInstanceOf(InvalidCommitException.class)
                    .hasMessage("Commit snapshot must not be null");
        }

        @Test
        @DisplayName("createRoot rejects null snapshot")
        void createRootRejectsNullSnapshot() {
            assertThatThrownBy(() -> Commit.createRoot(COMMIT_ID_1, RECIPE_ID, AUTHOR_ID, "Root message", null, NOW))
                    .isInstanceOf(InvalidCommitException.class)
                    .hasMessage("Commit snapshot must not be null");
        }
    }

    @Nested
    @DisplayName("Merge Commit Creation")
    class MergeCommitCreation {

        @Test
        @DisplayName("Creates valid merge commit linking parent and mergeParent")
        void createsMergeCommit() {
            Commit c1 = Commit.createRoot(COMMIT_ID_1, RECIPE_ID, AUTHOR_ID, "Initial Carbonara", carbonara100g, NOW);

            Commit c2 = Commit.createChild(
                    COMMIT_ID_2,
                    RECIPE_ID,
                    AUTHOR_ID,
                    c1,
                    "Increase guanciale to 150g",
                    carbonara150g,
                    NOW.plusSeconds(3600));

            Commit cExp = Commit.createChild(
                    COMMIT_ID_EXP,
                    RECIPE_ID,
                    AUTHOR_ID,
                    c1,
                    "Experiment with more pepper",
                    carbonaraMorePepper,
                    NOW.plusSeconds(3600));

            Commit c3 = Commit.createMerge(
                    COMMIT_ID_3,
                    RECIPE_ID,
                    AUTHOR_ID,
                    c2,
                    cExp,
                    "Merge branch exp/more-pepper into main",
                    carbonaraMorePepper,
                    NOW.plusSeconds(7200));

            assertThat(c3.getId()).isEqualTo(COMMIT_ID_3);
            assertThat(c3.getRecipeId()).isEqualTo(RECIPE_ID);
            assertThat(c3.getParentId()).isEqualTo(c2.getId());
            assertThat(c3.getMergeParentId()).isEqualTo(cExp.getId());
            assertThat(c3.isRoot()).isFalse();
            assertThat(c3.isMergeCommit()).isTrue();
            assertThat(c3.getHash()).isNotNull();
            assertThat(c3.getHash()).isNotEqualTo(c2.getHash());
            assertThat(c3.getHash()).isNotEqualTo(cExp.getHash());
        }

        @Test
        @DisplayName("Merge commit is allowed to have a snapshot equal to one of its parents (ours resolution)")
        void mergeCommitAllowsSnapshotEqualToParent() {
            Commit c1 = Commit.createRoot(COMMIT_ID_1, RECIPE_ID, AUTHOR_ID, "Initial Carbonara", carbonara100g, NOW);

            Commit c2 = Commit.createChild(
                    COMMIT_ID_2,
                    RECIPE_ID,
                    AUTHOR_ID,
                    c1,
                    "Increase guanciale to 150g",
                    carbonara150g,
                    NOW.plusSeconds(3600));

            Commit cExp = Commit.createChild(
                    COMMIT_ID_EXP,
                    RECIPE_ID,
                    AUTHOR_ID,
                    c1,
                    "Experiment with more pepper",
                    carbonaraMorePepper,
                    NOW.plusSeconds(3600));

            // Resolving merge in favor of c2's snapshot ("ours")
            Commit cMergeOurs = Commit.createMerge(
                    COMMIT_ID_3,
                    RECIPE_ID,
                    AUTHOR_ID,
                    c2,
                    cExp,
                    "Merge ours resolution",
                    c2.getSnapshot(),
                    NOW.plusSeconds(7200));

            assertThat(cMergeOurs.getSnapshot()).isEqualTo(c2.getSnapshot());
            assertThat(cMergeOurs.isMergeCommit()).isTrue();
        }

        @Test
        @DisplayName("createMerge rejects missing parent commits or null snapshot")
        void createMergeRejectsNullArguments() {
            Commit c1 = Commit.createRoot(COMMIT_ID_1, RECIPE_ID, AUTHOR_ID, "Initial Carbonara", carbonara100g, NOW);

            assertThatThrownBy(() -> Commit.createMerge(
                            COMMIT_ID_3, RECIPE_ID, AUTHOR_ID, null, c1, "Merge", carbonara150g, NOW))
                    .isInstanceOf(InvalidCommitException.class)
                    .hasMessage("Both parentCommit and mergeParentCommit are required for a merge commit");

            assertThatThrownBy(() -> Commit.createMerge(
                            COMMIT_ID_3, RECIPE_ID, AUTHOR_ID, c1, null, "Merge", carbonara150g, NOW))
                    .isInstanceOf(InvalidCommitException.class)
                    .hasMessage("Both parentCommit and mergeParentCommit are required for a merge commit");

            assertThatThrownBy(() -> Commit.createMerge(COMMIT_ID_3, RECIPE_ID, AUTHOR_ID, c1, c1, "Merge", null, NOW))
                    .isInstanceOf(InvalidCommitException.class)
                    .hasMessage("Commit snapshot must not be null");
        }
    }

    @Nested
    @DisplayName("No-op Child Commit Guard")
    class NoOpGuard {

        @Test
        @DisplayName("createChild rejects unchanged recipe snapshot")
        void rejectsUnchangedRecipeSnapshot() {
            Commit c1 = Commit.createRoot(COMMIT_ID_1, RECIPE_ID, AUTHOR_ID, "Initial Carbonara", carbonara100g, NOW);

            // Using identical snapshot content
            assertThatThrownBy(() -> Commit.createChild(
                            COMMIT_ID_2, RECIPE_ID, AUTHOR_ID, c1, "No change attempt", carbonara100g, NOW))
                    .isInstanceOf(InvalidCommitException.class)
                    .hasMessage("Cannot create a child commit with an unchanged recipe snapshot");
        }
    }

    @Nested
    @DisplayName("Lineage & Cross-Recipe Violations")
    class LineageViolations {

        @Test
        @DisplayName("createChild rejects parentCommit from a different recipeId")
        void createChildRejectsCrossRecipeParent() {
            Commit parentFromOtherRecipe = Commit.createRoot(
                    COMMIT_ID_1, OTHER_RECIPE_ID, AUTHOR_ID, "Initial other recipe", carbonara100g, NOW);

            assertThatThrownBy(() -> Commit.createChild(
                            COMMIT_ID_2,
                            RECIPE_ID,
                            AUTHOR_ID,
                            parentFromOtherRecipe,
                            "Child commit",
                            carbonara150g,
                            NOW))
                    .isInstanceOf(InvalidCommitException.class)
                    .hasMessage("Parent commit belongs to a different recipe");
        }

        @Test
        @DisplayName("createMerge rejects parent commits from different recipes")
        void createMergeRejectsCrossRecipeParents() {
            Commit c1 = Commit.createRoot(COMMIT_ID_1, RECIPE_ID, AUTHOR_ID, "Initial Carbonara", carbonara100g, NOW);

            Commit cOther =
                    Commit.createRoot(COMMIT_ID_2, OTHER_RECIPE_ID, AUTHOR_ID, "Other recipe", carbonara150g, NOW);

            assertThatThrownBy(() -> Commit.createMerge(
                            COMMIT_ID_3,
                            RECIPE_ID,
                            AUTHOR_ID,
                            c1,
                            cOther,
                            "Merge cross recipe",
                            carbonaraMorePepper,
                            NOW))
                    .isInstanceOf(InvalidCommitException.class)
                    .hasMessage("Both parent commits must belong to the same recipe");

            assertThatThrownBy(() -> Commit.createMerge(
                            COMMIT_ID_3,
                            RECIPE_ID,
                            AUTHOR_ID,
                            cOther,
                            c1,
                            "Merge cross recipe",
                            carbonaraMorePepper,
                            NOW))
                    .isInstanceOf(InvalidCommitException.class)
                    .hasMessage("Both parent commits must belong to the same recipe");
        }

        @Test
        @DisplayName("createMerge rejects identical parent and mergeParent")
        void createMergeRejectsIdenticalParents() {
            Commit c1 = Commit.createRoot(COMMIT_ID_1, RECIPE_ID, AUTHOR_ID, "Initial Carbonara", carbonara100g, NOW);

            assertThatThrownBy(() -> Commit.createMerge(
                            COMMIT_ID_2,
                            RECIPE_ID,
                            AUTHOR_ID,
                            c1,
                            c1,
                            "Merge with self as both parents",
                            carbonara150g,
                            NOW))
                    .isInstanceOf(InvalidCommitException.class)
                    .hasMessage("Commit parentId and mergeParentId must be distinct");
        }

        @Test
        @DisplayName("Constructor rejects root commit with mergeParentId")
        void constructorRejectsRootWithMergeParent() {
            CommitHash hash = CommitHash.calculate(carbonara100g, null, null);

            assertThatThrownBy(() -> Commit.builder()
                            .id(COMMIT_ID_1)
                            .recipeId(RECIPE_ID)
                            .authorId(AUTHOR_ID)
                            .parentId(null)
                            .mergeParentId(COMMIT_ID_2)
                            .hash(hash)
                            .message("Invalid root with merge parent")
                            .snapshot(carbonara100g)
                            .createdAt(NOW)
                            .build())
                    .isInstanceOf(InvalidCommitException.class)
                    .hasMessage("Root commit cannot have a mergeParentId");
        }

        @Test
        @DisplayName("Constructor rejects commit being its own parent")
        void constructorRejectsSelfParent() {
            CommitHash hash = CommitHash.calculate(carbonara100g, null, null);

            assertThatThrownBy(() -> Commit.builder()
                            .id(COMMIT_ID_1)
                            .recipeId(RECIPE_ID)
                            .authorId(AUTHOR_ID)
                            .parentId(COMMIT_ID_1)
                            .mergeParentId(null)
                            .hash(hash)
                            .message("Self parent")
                            .snapshot(carbonara100g)
                            .createdAt(NOW)
                            .build())
                    .isInstanceOf(InvalidCommitException.class)
                    .hasMessage("Commit cannot be its own parent");

            assertThatThrownBy(() -> Commit.builder()
                            .id(COMMIT_ID_1)
                            .recipeId(RECIPE_ID)
                            .authorId(AUTHOR_ID)
                            .parentId(COMMIT_ID_2)
                            .mergeParentId(COMMIT_ID_1)
                            .hash(hash)
                            .message("Self merge parent")
                            .snapshot(carbonara100g)
                            .createdAt(NOW)
                            .build())
                    .isInstanceOf(InvalidCommitException.class)
                    .hasMessage("Commit cannot be its own merge parent");
        }

        @Test
        @DisplayName("Constructor rejects identical parentId and mergeParentId")
        void constructorRejectsDuplicateParents() {
            CommitHash hash = CommitHash.calculate(carbonara100g, null, null);

            assertThatThrownBy(() -> Commit.builder()
                            .id(COMMIT_ID_1)
                            .recipeId(RECIPE_ID)
                            .authorId(AUTHOR_ID)
                            .parentId(COMMIT_ID_2)
                            .mergeParentId(COMMIT_ID_2)
                            .hash(hash)
                            .message("Duplicate parent IDs")
                            .snapshot(carbonara100g)
                            .createdAt(NOW)
                            .build())
                    .isInstanceOf(InvalidCommitException.class)
                    .hasMessage("Commit parentId and mergeParentId must be distinct");
        }
    }

    @Nested
    @DisplayName("Validation & Required Fields")
    class ValidationAndRequiredFields {

        private Commit.CommitBuilder validBuilder() {
            CommitHash hash = CommitHash.calculate(carbonara100g, null, null);
            return Commit.builder()
                    .id(COMMIT_ID_1)
                    .recipeId(RECIPE_ID)
                    .authorId(AUTHOR_ID)
                    .parentId(null)
                    .mergeParentId(null)
                    .hash(hash)
                    .message("Valid commit message")
                    .snapshot(carbonara100g)
                    .createdAt(NOW);
        }

        @Test
        @DisplayName("Rejects null id")
        void rejectsNullId() {
            assertThatThrownBy(() -> validBuilder().id(null).build())
                    .isInstanceOf(InvalidCommitException.class)
                    .hasMessage("Commit id must not be null");
        }

        @Test
        @DisplayName("Rejects null recipeId")
        void rejectsNullRecipeId() {
            assertThatThrownBy(() -> validBuilder().recipeId(null).build())
                    .isInstanceOf(InvalidCommitException.class)
                    .hasMessage("Commit recipeId must not be null");
        }

        @Test
        @DisplayName("Rejects null authorId")
        void rejectsNullAuthorId() {
            assertThatThrownBy(() -> validBuilder().authorId(null).build())
                    .isInstanceOf(InvalidCommitException.class)
                    .hasMessage("Commit authorId must not be null");
        }

        @Test
        @DisplayName("Rejects null hash")
        void rejectsNullHash() {
            assertThatThrownBy(() -> validBuilder().hash(null).build())
                    .isInstanceOf(InvalidCommitException.class)
                    .hasMessage("Commit hash must not be null");
        }

        @Test
        @DisplayName("Rejects null snapshot")
        void rejectsNullSnapshot() {
            assertThatThrownBy(() -> validBuilder().snapshot(null).build())
                    .isInstanceOf(InvalidCommitException.class)
                    .hasMessage("Commit snapshot must not be null");
        }

        @Test
        @DisplayName("Rejects null createdAt")
        void rejectsNullCreatedAt() {
            assertThatThrownBy(() -> validBuilder().createdAt(null).build())
                    .isInstanceOf(InvalidCommitException.class)
                    .hasMessage("Commit createdAt must not be null");
        }

        @ParameterizedTest
        @NullAndEmptySource
        @ValueSource(strings = {" ", "\t", "\n"})
        @DisplayName("Rejects null or blank message")
        void rejectsNullOrBlankMessage(String message) {
            assertThatThrownBy(() -> validBuilder().message(message).build())
                    .isInstanceOf(InvalidCommitException.class)
                    .hasMessage("Commit message must not be null or blank");
        }

        @Test
        @DisplayName("Collapses whitespace and trims message")
        void collapsesWhitespaceAndTrimsMessage() {
            Commit commit = validBuilder()
                    .message("  Toss pasta \t with rendered fat   and eggs  \n  ")
                    .build();

            assertThat(commit.getMessage()).isEqualTo("Toss pasta with rendered fat and eggs");
        }

        @Test
        @DisplayName("Accepts message up to 500 characters and rejects 501 characters")
        void messageLengthBoundaries() {
            String message500 = "a".repeat(500);
            Commit commit = validBuilder().message(message500).build();
            assertThat(commit.getMessage()).hasSize(500);

            String message501 = "a".repeat(501);
            assertThatThrownBy(() -> validBuilder().message(message501).build())
                    .isInstanceOf(InvalidCommitException.class)
                    .hasMessage("Commit message must not exceed 500 characters");
        }

        @Test
        @DisplayName("Builder toBuilder functionality")
        void toBuilderFunctionality() {
            Commit commit = validBuilder().build();
            Commit modified = commit.toBuilder().message("Updated message").build();

            assertThat(modified.getId()).isEqualTo(commit.getId());
            assertThat(modified.getMessage()).isEqualTo("Updated message");
        }
    }
}
