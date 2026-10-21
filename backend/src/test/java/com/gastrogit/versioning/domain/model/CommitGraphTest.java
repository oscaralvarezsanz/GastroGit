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
import com.gastrogit.versioning.domain.exception.InvalidCommitGraphException;
import com.gastrogit.versioning.domain.exception.NonFastForwardException;
import java.time.Instant;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;

class CommitGraphTest {

    private static final UUID RECIPE_ID = UUID.fromString("00000000-0000-0000-0000-000000000001");
    private static final UUID OTHER_RECIPE_ID = UUID.fromString("00000000-0000-0000-0000-000000000099");
    private static final UUID AUTHOR_ID = UUID.fromString("00000000-0000-0000-0000-000000000002");
    private static final Instant T0 = Instant.parse("2026-10-21T10:00:00Z");

    private RecipeSnapshot baseSnapshot;
    private RecipeSnapshot snapshot2;
    private RecipeSnapshot snapshot3;
    private RecipeSnapshot snapshot4;
    private RecipeSnapshot snapshot5;
    private RecipeSnapshot snapshot6;

    @BeforeEach
    void setUp() {
        RecipeIngredient pasta = RecipeIngredient.builder()
                .name("Spaghetti")
                .quantity(Quantity.of(320, Unit.GRAM))
                .anchor(true)
                .build();
        RecipeIngredient guanciale = RecipeIngredient.builder()
                .name("Guanciale")
                .quantity(Quantity.of(100, Unit.GRAM))
                .build();

        CookingStep step = CookingStep.builder()
                .id(StepId.of("step-1"))
                .stepNumber(1)
                .instruction("Boil pasta and crisp guanciale")
                .build();

        CookingMetadata metadata = CookingMetadata.builder()
                .servings(4)
                .prepTimeMinutes(10)
                .cookTimeMinutes(15)
                .difficulty(Difficulty.MEDIUM)
                .build();

        baseSnapshot = RecipeSnapshot.builder()
                .ingredients(List.of(pasta))
                .steps(List.of(step))
                .metadata(metadata)
                .build();

        snapshot2 =
                baseSnapshot.toBuilder().ingredients(List.of(pasta, guanciale)).build();

        RecipeIngredient pepper = RecipeIngredient.builder()
                .name("Black Pepper")
                .quantity(Quantity.of(5, Unit.GRAM))
                .build();
        snapshot3 = baseSnapshot.toBuilder().ingredients(List.of(pasta, pepper)).build();

        snapshot4 = baseSnapshot.toBuilder()
                .ingredients(List.of(pasta, guanciale, pepper))
                .build();

        RecipeIngredient cheese = RecipeIngredient.builder()
                .name("Pecorino Romano")
                .quantity(Quantity.of(50, Unit.GRAM))
                .build();
        snapshot5 = snapshot4.toBuilder()
                .ingredients(List.of(pasta, guanciale, pepper, cheese))
                .build();

        RecipeIngredient yolk = RecipeIngredient.builder()
                .name("Egg Yolk")
                .quantity(Quantity.of(4, Unit.UNIT))
                .build();
        snapshot6 = snapshot4.toBuilder()
                .ingredients(List.of(pasta, guanciale, pepper, yolk))
                .build();
    }

    private Commit createCommit(
            UUID id,
            UUID recipeId,
            UUID authorId,
            UUID parentId,
            UUID mergeParentId,
            String message,
            RecipeSnapshot snapshot,
            Instant createdAt) {
        CommitHash hash = CommitHash.calculate(
                snapshot,
                parentId != null ? CommitHash.of("0".repeat(64)) : null,
                mergeParentId != null ? CommitHash.of("1".repeat(64)) : null);
        return Commit.builder()
                .id(id)
                .recipeId(recipeId)
                .authorId(authorId)
                .parentId(parentId)
                .mergeParentId(mergeParentId)
                .hash(hash)
                .message(message)
                .snapshot(snapshot)
                .createdAt(createdAt)
                .build();
    }

    @Nested
    @DisplayName("1. Linear History")
    class LinearHistoryTests {

        @Test
        @DisplayName("c1 -> c2 -> c3: firstParentHistory and fullHistory both return [c3, c2, c1]")
        void linearHistoryReturnsCorrectOrder() {
            UUID id1 = UUID.randomUUID();
            UUID id2 = UUID.randomUUID();
            UUID id3 = UUID.randomUUID();

            Commit c1 = Commit.createRoot(id1, RECIPE_ID, AUTHOR_ID, "Root c1", baseSnapshot, T0);
            Commit c2 = Commit.createChild(id2, RECIPE_ID, AUTHOR_ID, c1, "Child c2", snapshot2, T0.plusSeconds(60));
            Commit c3 = Commit.createChild(id3, RECIPE_ID, AUTHOR_ID, c2, "Child c3", snapshot3, T0.plusSeconds(120));

            CommitGraph graph = CommitGraph.of(List.of(c1, c2, c3));

            assertThat(graph.getRecipeId()).isEqualTo(RECIPE_ID);
            assertThat(graph.getCommitsById()).containsOnlyKeys(id1, id2, id3);

            List<Commit> firstParent = graph.firstParentHistory(id3);
            assertThat(firstParent).containsExactly(c3, c2, c1);

            List<Commit> full = graph.fullHistory(id3);
            assertThat(full).containsExactly(c3, c2, c1);

            // Root commit history
            assertThat(graph.firstParentHistory(id1)).containsExactly(c1);
            assertThat(graph.fullHistory(id1)).containsExactly(c1);
        }
    }

    @Nested
    @DisplayName("2. Branching & Merge Diamond")
    class BranchingAndMergeDiamondTests {

        @Test
        @DisplayName("Diamond merge c1 -> (c2, c3) -> c4: firstParentHistory and fullHistory deduplicate c1")
        void diamondMergeOrderAndDeduplication() {
            UUID id1 = UUID.randomUUID();
            UUID id2 = UUID.randomUUID();
            UUID id3 = UUID.randomUUID();
            UUID id4 = UUID.randomUUID();

            Commit c1 = Commit.createRoot(id1, RECIPE_ID, AUTHOR_ID, "c1", baseSnapshot, T0);
            Commit c2 = Commit.createChild(id2, RECIPE_ID, AUTHOR_ID, c1, "c2 on main", snapshot2, T0.plusSeconds(60));
            Commit c3 = Commit.createChild(id3, RECIPE_ID, AUTHOR_ID, c1, "c3 on exp", snapshot3, T0.plusSeconds(120));
            Commit c4 = Commit.createMerge(
                    id4, RECIPE_ID, AUTHOR_ID, c2, c3, "c4 merge exp into main", snapshot4, T0.plusSeconds(180));

            CommitGraph graph = CommitGraph.of(List.of(c1, c2, c3, c4));

            List<Commit> firstParent = graph.firstParentHistory(id4);
            assertThat(firstParent).containsExactly(c4, c2, c1);

            List<Commit> full = graph.fullHistory(id4);
            assertThat(full).containsExactly(c4, c2, c3, c1);

            // Reverse collection order to verify DFS traversal and color cache
            CommitGraph reverseOrderGraph = CommitGraph.of(List.of(c4, c2, c3, c1));
            assertThat(reverseOrderGraph.fullHistory(id4)).containsExactly(c4, c2, c3, c1);
        }

        @Test
        @DisplayName("History traversal and distance computation where mergeParent was already visited")
        void mergeParentAlreadyVisitedInHistoryAndDistances() {
            UUID id0 = UUID.randomUUID();
            UUID id1 = UUID.randomUUID();
            UUID id2 = UUID.randomUUID();
            UUID idM1 = UUID.randomUUID();
            UUID idM2 = UUID.randomUUID();

            Commit c0 = Commit.createRoot(id0, RECIPE_ID, AUTHOR_ID, "c0", baseSnapshot, T0);
            Commit c1 = Commit.createChild(id1, RECIPE_ID, AUTHOR_ID, c0, "c1", snapshot2, T0.plusSeconds(10));
            Commit c2 = Commit.createChild(id2, RECIPE_ID, AUTHOR_ID, c0, "c2", snapshot3, T0.plusSeconds(20));

            // m1 merges c1 (parent) and c2 (mergeParent)
            Commit m1 = Commit.createMerge(idM1, RECIPE_ID, AUTHOR_ID, c1, c2, "m1", snapshot4, T0.plusSeconds(30));
            // m2 merges c2 (parent) and m1 (mergeParent)
            Commit m2 = Commit.createMerge(idM2, RECIPE_ID, AUTHOR_ID, c2, m1, "m2", snapshot5, T0.plusSeconds(40));

            CommitGraph graph = CommitGraph.of(List.of(c0, c1, c2, m1, m2));

            // When traversing m2:
            // m2.parentId (c2) is queued, m2.mergeParentId (m1) is queued.
            // m1 also has mergeParentId (c2) which was already visited!
            List<Commit> full = graph.fullHistory(idM2);
            assertThat(full).containsExactly(m2, c2, m1, c0, c1);

            // LCA calculation triggers computeAncestorDistances on m2
            assertThat(graph.findLowestCommonAncestor(idM2, id1)).contains(c1);
        }
    }

    @Nested
    @DisplayName("3. Ancestry (isAncestor)")
    class AncestryTests {

        @Test
        @DisplayName("Reflexive, direct, transitive and diverged ancestry checks")
        void ancestryChecks() {
            UUID id1 = UUID.randomUUID();
            UUID id2 = UUID.randomUUID();
            UUID id3 = UUID.randomUUID();
            UUID id4 = UUID.randomUUID();

            Commit c1 = Commit.createRoot(id1, RECIPE_ID, AUTHOR_ID, "c1", baseSnapshot, T0);
            Commit c2 = Commit.createChild(id2, RECIPE_ID, AUTHOR_ID, c1, "c2", snapshot2, T0.plusSeconds(60));
            Commit c3 = Commit.createChild(id3, RECIPE_ID, AUTHOR_ID, c1, "c3", snapshot3, T0.plusSeconds(120));
            Commit c4 =
                    Commit.createMerge(id4, RECIPE_ID, AUTHOR_ID, c2, c3, "c4 merge", snapshot4, T0.plusSeconds(180));

            CommitGraph graph = CommitGraph.of(List.of(c1, c2, c3, c4));

            // Reflexive
            assertThat(graph.isAncestor(id2, id2)).isTrue();
            assertThat(graph.isAncestor(id1, id1)).isTrue();
            assertThat(graph.isAncestor(id4, id4)).isTrue();

            // Direct & Transitive
            assertThat(graph.isAncestor(id1, id4)).isTrue();
            assertThat(graph.isAncestor(id2, id4)).isTrue();
            assertThat(graph.isAncestor(id3, id4)).isTrue(); // via mergeParentId
            assertThat(graph.isAncestor(id1, id2)).isTrue();
            assertThat(graph.isAncestor(id1, id3)).isTrue();

            // Non-ancestor / diverged
            assertThat(graph.isAncestor(id2, id3)).isFalse();
            assertThat(graph.isAncestor(id3, id2)).isFalse();
            assertThat(graph.isAncestor(id4, id1)).isFalse();
            assertThat(graph.isAncestor(id4, id2)).isFalse();
        }

        @Test
        @DisplayName("isAncestor throws InvalidCommitGraphException when unknown commit is queried")
        void isAncestorUnknownCommitThrows() {
            UUID id1 = UUID.randomUUID();
            Commit c1 = Commit.createRoot(id1, RECIPE_ID, AUTHOR_ID, "c1", baseSnapshot, T0);
            CommitGraph graph = CommitGraph.of(List.of(c1));

            UUID unknownId = UUID.randomUUID();
            assertThatThrownBy(() -> graph.isAncestor(unknownId, id1))
                    .isInstanceOf(InvalidCommitGraphException.class)
                    .hasMessageContaining("Commit not found in graph");
            assertThatThrownBy(() -> graph.isAncestor(id1, unknownId))
                    .isInstanceOf(InvalidCommitGraphException.class)
                    .hasMessageContaining("Commit not found in graph");
            assertThatThrownBy(() -> graph.isAncestor(null, id1))
                    .isInstanceOf(InvalidCommitGraphException.class)
                    .hasMessageContaining("Commit id must not be null");
        }
    }

    @Nested
    @DisplayName("4. Lowest Common Ancestor (findLowestCommonAncestor)")
    class LowestCommonAncestorTests {

        @Test
        @DisplayName("LCA computation across same commit, ancestor/descendant, diverged, and post-merge DAG")
        void lowestCommonAncestorCalculations() {
            UUID id1 = UUID.randomUUID();
            UUID id2 = UUID.randomUUID();
            UUID id3 = UUID.randomUUID();
            UUID id4 = UUID.randomUUID();
            UUID id5 = UUID.randomUUID();
            UUID id6 = UUID.randomUUID();

            Commit c1 = Commit.createRoot(id1, RECIPE_ID, AUTHOR_ID, "c1", baseSnapshot, T0);
            Commit c2 = Commit.createChild(id2, RECIPE_ID, AUTHOR_ID, c1, "c2", snapshot2, T0.plusSeconds(60));
            Commit c3 = Commit.createChild(id3, RECIPE_ID, AUTHOR_ID, c1, "c3", snapshot3, T0.plusSeconds(120));
            Commit c4 =
                    Commit.createMerge(id4, RECIPE_ID, AUTHOR_ID, c2, c3, "c4 merge", snapshot4, T0.plusSeconds(180));
            Commit c5 = Commit.createChild(id5, RECIPE_ID, AUTHOR_ID, c4, "c5 on main", snapshot5, T0.plusSeconds(240));
            Commit c6 = Commit.createChild(id6, RECIPE_ID, AUTHOR_ID, c3, "c6 on exp", snapshot6, T0.plusSeconds(300));

            CommitGraph graph = CommitGraph.of(List.of(c1, c2, c3, c4, c5, c6));

            // Same commit: LCA(c2, c2) is c2
            assertThat(graph.findLowestCommonAncestor(id2, id2)).contains(c2);

            // Ancestor / descendant: LCA(c1, c4) is c1; LCA(c2, c4) is c2
            assertThat(graph.findLowestCommonAncestor(id1, id4)).contains(c1);
            assertThat(graph.findLowestCommonAncestor(id4, id1)).contains(c1);
            assertThat(graph.findLowestCommonAncestor(id2, id4)).contains(c2);

            // Diverged branches: LCA(c2, c3) is c1
            assertThat(graph.findLowestCommonAncestor(id2, id3)).contains(c1);
            assertThat(graph.findLowestCommonAncestor(id3, id2)).contains(c1);

            // Post-merge further evolution: LCA(c5, c6) is c3 (not c1)
            assertThat(graph.findLowestCommonAncestor(id5, id6)).contains(c3);
            assertThat(graph.findLowestCommonAncestor(id6, id5)).contains(c3);
        }

        @Test
        @DisplayName("LCA with multiple roots (disconnected components) returns Optional.empty()")
        void lcaWithDisconnectedRootsReturnsEmpty() {
            UUID id1 = UUID.randomUUID();
            UUID id2 = UUID.randomUUID();

            Commit c1 = Commit.createRoot(id1, RECIPE_ID, AUTHOR_ID, "Root 1", baseSnapshot, T0);
            Commit c2 = Commit.createRoot(id2, RECIPE_ID, AUTHOR_ID, "Root 2", snapshot2, T0.plusSeconds(10));

            CommitGraph graph = CommitGraph.of(List.of(c1, c2));

            assertThat(graph.findLowestCommonAncestor(id1, id2)).isEmpty();
        }

        @Test
        @DisplayName("LCA tie breaking between multiple maximal ancestors")
        void lcaTieBreaking() {
            // Criss-cross merge where both A and B are maximal common ancestors
            // Root c0 -> cA, cB
            // c1 merges (cA, cB)
            // c2 merges (cB, cA)
            UUID id0 = UUID.randomUUID();
            UUID idA = UUID.fromString("00000000-0000-0000-0000-000000000001");
            UUID idB = UUID.fromString("00000000-0000-0000-0000-000000000002");
            UUID id1 = UUID.randomUUID();
            UUID id2 = UUID.randomUUID();

            Commit c0 = Commit.createRoot(id0, RECIPE_ID, AUTHOR_ID, "c0", baseSnapshot, T0);
            // cA has earlier created_at, cB has later created_at
            Commit cA = Commit.createChild(idA, RECIPE_ID, AUTHOR_ID, c0, "cA", snapshot2, T0.plusSeconds(10));
            Commit cB = Commit.createChild(idB, RECIPE_ID, AUTHOR_ID, c0, "cB", snapshot3, T0.plusSeconds(20));

            Commit c1 = Commit.createMerge(id1, RECIPE_ID, AUTHOR_ID, cA, cB, "c1", snapshot4, T0.plusSeconds(30));
            Commit c2 = Commit.createMerge(id2, RECIPE_ID, AUTHOR_ID, cB, cA, "c2", snapshot5, T0.plusSeconds(40));

            CommitGraph graph = CommitGraph.of(List.of(c0, cA, cB, c1, c2));

            // In LCA(c1, c2):
            // distA to cA is 1, to cB is 1. (sum = 2)
            // distB to cA is 1, to cB is 1. (sum = 2)
            // Neither cA nor cB is an ancestor of the other. Both are maximal common ancestors.
            // Distance sums are equal (2 vs 2).
            // distA is equal (1 vs 1).
            // Tie-break by createdAt descending: cB has T0+20s vs cA has T0+10s. So cB wins!
            assertThat(graph.findLowestCommonAncestor(id1, id2)).contains(cB);

            // Now test when createdAt is also equal: tie-break by UUID natural order
            Instant sameTime = T0.plusSeconds(15);
            Commit cA_same = createCommit(idA, RECIPE_ID, AUTHOR_ID, id0, null, "cA", snapshot2, sameTime);
            Commit cB_same = createCommit(idB, RECIPE_ID, AUTHOR_ID, id0, null, "cB", snapshot3, sameTime);
            Commit c1_same = createCommit(id1, RECIPE_ID, AUTHOR_ID, idA, idB, "c1", snapshot4, T0.plusSeconds(30));
            Commit c2_same = createCommit(id2, RECIPE_ID, AUTHOR_ID, idB, idA, "c2", snapshot5, T0.plusSeconds(40));

            CommitGraph graph2 = CommitGraph.of(List.of(c0, cA_same, cB_same, c1_same, c2_same));
            // idA ("...0001") < idB ("...0002"), so idA wins by UUID natural order
            assertThat(graph2.findLowestCommonAncestor(id1, id2)).contains(cA_same);
        }

        @Test
        @DisplayName("findLowestCommonAncestor throws when commit ID is null or missing")
        void lcaThrowsOnInvalidIds() {
            UUID id1 = UUID.randomUUID();
            Commit c1 = Commit.createRoot(id1, RECIPE_ID, AUTHOR_ID, "c1", baseSnapshot, T0);
            CommitGraph graph = CommitGraph.of(List.of(c1));

            UUID unknownId = UUID.randomUUID();
            assertThatThrownBy(() -> graph.findLowestCommonAncestor(null, id1))
                    .isInstanceOf(InvalidCommitGraphException.class);
            assertThatThrownBy(() -> graph.findLowestCommonAncestor(id1, null))
                    .isInstanceOf(InvalidCommitGraphException.class);
            assertThatThrownBy(() -> graph.findLowestCommonAncestor(unknownId, id1))
                    .isInstanceOf(InvalidCommitGraphException.class);
            assertThatThrownBy(() -> graph.findLowestCommonAncestor(id1, unknownId))
                    .isInstanceOf(InvalidCommitGraphException.class);
        }
    }

    @Nested
    @DisplayName("5. Multi-commit fastForward")
    class FastForwardTests {

        private UUID id1;
        private UUID id2;
        private UUID id3;
        private UUID id4;
        private Commit c1;
        private Commit c2;
        private Commit c3;
        private Commit c4;
        private CommitGraph graph;
        private Branch mainBranch;

        @BeforeEach
        void initDag() {
            id1 = UUID.randomUUID();
            id2 = UUID.randomUUID();
            id3 = UUID.randomUUID();
            id4 = UUID.randomUUID();

            c1 = Commit.createRoot(id1, RECIPE_ID, AUTHOR_ID, "c1", baseSnapshot, T0);
            c2 = Commit.createChild(id2, RECIPE_ID, AUTHOR_ID, c1, "c2", snapshot2, T0.plusSeconds(60));
            c3 = Commit.createChild(id3, RECIPE_ID, AUTHOR_ID, c1, "c3", snapshot3, T0.plusSeconds(120));
            c4 = Commit.createMerge(id4, RECIPE_ID, AUTHOR_ID, c2, c3, "c4", snapshot4, T0.plusSeconds(180));

            graph = CommitGraph.of(List.of(c1, c2, c3, c4));
            mainBranch = Branch.create(UUID.randomUUID(), RECIPE_ID, BranchName.MAIN, c1, T0);
        }

        @Test
        @DisplayName("Fast-forwarding main from c1 directly to c4 succeeds and updates head")
        void multiCommitFastForwardSucceeds() {
            Branch advanced = graph.fastForward(mainBranch, id1, id4);
            assertThat(advanced.getHeadCommitId()).isEqualTo(id4);
            assertThat(advanced.getId()).isEqualTo(mainBranch.getId());
            assertThat(advanced.getName()).isEqualTo(BranchName.MAIN);
        }

        @Test
        @DisplayName("Fast-forward throws NonFastForwardException on wrong expected head")
        void fastForwardWrongExpectedHeadThrows() {
            assertThatThrownBy(() -> graph.fastForward(mainBranch, id2, id4))
                    .isInstanceOf(NonFastForwardException.class)
                    .hasMessageContaining("Branch head has moved");
        }

        @Test
        @DisplayName("Fast-forward throws NonFastForwardException on same commit (c1 -> c1)")
        void fastForwardSameCommitThrows() {
            assertThatThrownBy(() -> graph.fastForward(mainBranch, id1, id1))
                    .isInstanceOf(NonFastForwardException.class)
                    .hasMessageContaining("is not a strict descendant");
        }

        @Test
        @DisplayName("Fast-forward throws NonFastForwardException backwards (c4 -> c1)")
        void fastForwardBackwardsThrows() {
            Branch branchAtC4 = mainBranch.toBuilder().headCommitId(id4).build();
            assertThatThrownBy(() -> graph.fastForward(branchAtC4, id4, id1))
                    .isInstanceOf(NonFastForwardException.class)
                    .hasMessageContaining("is not a strict descendant");
        }

        @Test
        @DisplayName("Fast-forward throws NonFastForwardException across diverged branches (c2 -> c3)")
        void fastForwardDivergedThrows() {
            Branch branchAtC2 = mainBranch.toBuilder().headCommitId(id2).build();
            assertThatThrownBy(() -> graph.fastForward(branchAtC2, id2, id3))
                    .isInstanceOf(NonFastForwardException.class)
                    .hasMessageContaining("is not a strict descendant");
        }

        @Test
        @DisplayName("fastForward validates null arguments and recipe match")
        void fastForwardValidation() {
            UUID unknown = UUID.randomUUID();

            assertThatThrownBy(() -> graph.fastForward(null, id1, id4))
                    .isInstanceOf(InvalidBranchException.class)
                    .hasMessageContaining("Branch must not be null");

            Branch otherRecipeBranch = Branch.create(
                    UUID.randomUUID(),
                    OTHER_RECIPE_ID,
                    BranchName.MAIN,
                    Commit.createRoot(UUID.randomUUID(), OTHER_RECIPE_ID, AUTHOR_ID, "other", baseSnapshot, T0),
                    T0);
            assertThatThrownBy(() -> graph.fastForward(otherRecipeBranch, id1, id4))
                    .isInstanceOf(InvalidBranchException.class)
                    .hasMessageContaining("Branch belongs to a different recipe");

            assertThatThrownBy(() -> graph.fastForward(mainBranch, null, id4))
                    .isInstanceOf(InvalidBranchException.class)
                    .hasMessageContaining("Expected head commit id must not be null");

            assertThatThrownBy(() -> graph.fastForward(mainBranch, id1, null))
                    .isInstanceOf(InvalidCommitGraphException.class)
                    .hasMessageContaining("Commit id must not be null");

            assertThatThrownBy(() -> graph.fastForward(mainBranch, id1, unknown))
                    .isInstanceOf(InvalidCommitGraphException.class)
                    .hasMessageContaining("Commit not found in graph");

            Branch branchWithUnknownHead =
                    mainBranch.toBuilder().headCommitId(unknown).build();
            assertThatThrownBy(() -> graph.fastForward(branchWithUnknownHead, unknown, id4))
                    .isInstanceOf(InvalidCommitGraphException.class)
                    .hasMessageContaining("Commit not found in graph");
        }
    }

    @Nested
    @DisplayName("6. Graph Validation Errors (InvalidCommitGraphException)")
    class GraphValidationTests {

        @Test
        @DisplayName("Empty or null collection throws InvalidCommitGraphException")
        void emptyOrNullCollectionThrows() {
            assertThatThrownBy(() -> CommitGraph.of(null))
                    .isInstanceOf(InvalidCommitGraphException.class)
                    .hasMessageContaining("Commits collection must not be null or empty");

            assertThatThrownBy(() -> CommitGraph.of(Collections.emptyList()))
                    .isInstanceOf(InvalidCommitGraphException.class)
                    .hasMessageContaining("Commits collection must not be null or empty");

            List<Commit> withNull = new ArrayList<>();
            withNull.add(null);
            assertThatThrownBy(() -> CommitGraph.of(withNull))
                    .isInstanceOf(InvalidCommitGraphException.class)
                    .hasMessageContaining("Commit collection must not contain null elements");
        }

        @Test
        @DisplayName("Commits from different recipeIds throw InvalidCommitGraphException")
        void mixedRecipeCommitsThrow() {
            UUID id1 = UUID.randomUUID();
            UUID id2 = UUID.randomUUID();
            Commit c1 = Commit.createRoot(id1, RECIPE_ID, AUTHOR_ID, "c1", baseSnapshot, T0);
            Commit c2 = Commit.createRoot(id2, OTHER_RECIPE_ID, AUTHOR_ID, "c2", baseSnapshot, T0);

            assertThatThrownBy(() -> CommitGraph.of(List.of(c1, c2)))
                    .isInstanceOf(InvalidCommitGraphException.class)
                    .hasMessageContaining("belongs to recipe");
        }

        @Test
        @DisplayName("Duplicate commit IDs throw InvalidCommitGraphException")
        void duplicateCommitIdsThrow() {
            UUID id1 = UUID.randomUUID();
            Commit c1 = Commit.createRoot(id1, RECIPE_ID, AUTHOR_ID, "c1", baseSnapshot, T0);
            Commit c1dup =
                    Commit.createRoot(id1, RECIPE_ID, AUTHOR_ID, "c1 duplicate", baseSnapshot, T0.plusSeconds(5));

            assertThatThrownBy(() -> CommitGraph.of(List.of(c1, c1dup)))
                    .isInstanceOf(InvalidCommitGraphException.class)
                    .hasMessageContaining("Duplicate commit id found");
        }

        @Test
        @DisplayName("Missing parentId throws InvalidCommitGraphException")
        void missingParentIdThrows() {
            UUID id1 = UUID.randomUUID();
            UUID missingParentId = UUID.randomUUID();
            Commit c1 = createCommit(id1, RECIPE_ID, AUTHOR_ID, missingParentId, null, "Child", baseSnapshot, T0);

            assertThatThrownBy(() -> CommitGraph.of(List.of(c1)))
                    .isInstanceOf(InvalidCommitGraphException.class)
                    .hasMessageContaining("Missing parent commit");
        }

        @Test
        @DisplayName("Missing mergeParentId throws InvalidCommitGraphException")
        void missingMergeParentIdThrows() {
            UUID id1 = UUID.randomUUID();
            UUID id2 = UUID.randomUUID();
            UUID missingMergeParentId = UUID.randomUUID();

            Commit c1 = Commit.createRoot(id1, RECIPE_ID, AUTHOR_ID, "c1", baseSnapshot, T0);
            Commit c2 = createCommit(
                    id2,
                    RECIPE_ID,
                    AUTHOR_ID,
                    id1,
                    missingMergeParentId,
                    "Merge commit",
                    snapshot2,
                    T0.plusSeconds(60));

            assertThatThrownBy(() -> CommitGraph.of(List.of(c1, c2)))
                    .isInstanceOf(InvalidCommitGraphException.class)
                    .hasMessageContaining("Missing merge parent commit");
        }

        @Test
        @DisplayName("Artificial 2-node cycle throws InvalidCommitGraphException")
        void twoNodeCycleThrows() {
            UUID idA = UUID.randomUUID();
            UUID idB = UUID.randomUUID();

            Commit a = createCommit(idA, RECIPE_ID, AUTHOR_ID, idB, null, "A", baseSnapshot, T0);
            Commit b = createCommit(idB, RECIPE_ID, AUTHOR_ID, idA, null, "B", snapshot2, T0.plusSeconds(60));

            assertThatThrownBy(() -> CommitGraph.of(List.of(a, b)))
                    .isInstanceOf(InvalidCommitGraphException.class)
                    .hasMessageContaining("Cycle detected in commit graph");
        }

        @Test
        @DisplayName("Cycle involving mergeParentId throws InvalidCommitGraphException")
        void cycleViaMergeParentThrows() {
            UUID idA = UUID.randomUUID();
            UUID idB = UUID.randomUUID();
            UUID idRoot = UUID.randomUUID();

            Commit root = Commit.createRoot(idRoot, RECIPE_ID, AUTHOR_ID, "root", baseSnapshot, T0);
            // a has parent root and mergeParent b
            // b has parent root and mergeParent a
            Commit a = createCommit(idA, RECIPE_ID, AUTHOR_ID, idRoot, idB, "A", snapshot2, T0.plusSeconds(60));
            Commit b = createCommit(idB, RECIPE_ID, AUTHOR_ID, idRoot, idA, "B", snapshot3, T0.plusSeconds(120));

            assertThatThrownBy(() -> CommitGraph.of(List.of(a, b, root)))
                    .isInstanceOf(InvalidCommitGraphException.class)
                    .hasMessageContaining("Cycle detected in commit graph");
        }

        @Test
        @DisplayName("Direct constructor invariant tests (null recipeId, null map, null keys/values, mismatched id)")
        void constructorDirectValidation() {
            UUID id1 = UUID.randomUUID();
            Commit c1 = Commit.createRoot(id1, RECIPE_ID, AUTHOR_ID, "c1", baseSnapshot, T0);
            Map<UUID, Commit> validMap = Map.of(id1, c1);

            assertThatThrownBy(() -> new CommitGraph(null, validMap))
                    .isInstanceOf(InvalidCommitGraphException.class)
                    .hasMessageContaining("Recipe id must not be null");

            assertThatThrownBy(() -> new CommitGraph(RECIPE_ID, null))
                    .isInstanceOf(InvalidCommitGraphException.class)
                    .hasMessageContaining("Commits map must not be null or empty");

            assertThatThrownBy(() -> new CommitGraph(RECIPE_ID, Map.of()))
                    .isInstanceOf(InvalidCommitGraphException.class)
                    .hasMessageContaining("Commits map must not be null or empty");

            Map<UUID, Commit> mapWithNullKey = new HashMap<>();
            mapWithNullKey.put(null, c1);
            assertThatThrownBy(() -> new CommitGraph(RECIPE_ID, mapWithNullKey))
                    .isInstanceOf(InvalidCommitGraphException.class)
                    .hasMessageContaining("Commits map must not contain null keys or values");

            Map<UUID, Commit> mapWithNullValue = new HashMap<>();
            mapWithNullValue.put(id1, null);
            assertThatThrownBy(() -> new CommitGraph(RECIPE_ID, mapWithNullValue))
                    .isInstanceOf(InvalidCommitGraphException.class)
                    .hasMessageContaining("Commits map must not contain null keys or values");

            Map<UUID, Commit> mapWithMismatchedKey = Map.of(UUID.randomUUID(), c1);
            assertThatThrownBy(() -> new CommitGraph(RECIPE_ID, mapWithMismatchedKey))
                    .isInstanceOf(InvalidCommitGraphException.class)
                    .hasMessageContaining("Commit id does not match map key");

            // Builder / toBuilder check
            CommitGraph graph = CommitGraph.builder()
                    .recipeId(RECIPE_ID)
                    .commitsById(validMap)
                    .build();
            assertThat(graph.getRecipeId()).isEqualTo(RECIPE_ID);
            CommitGraph copy = graph.toBuilder().build();
            assertThat(copy).isEqualTo(graph);
        }

        @Test
        @DisplayName("getCommit throws when commitId is null or missing")
        void getCommitThrows() {
            UUID id1 = UUID.randomUUID();
            Commit c1 = Commit.createRoot(id1, RECIPE_ID, AUTHOR_ID, "c1", baseSnapshot, T0);
            CommitGraph graph = CommitGraph.of(List.of(c1));

            assertThatThrownBy(() -> graph.getCommit(null))
                    .isInstanceOf(InvalidCommitGraphException.class)
                    .hasMessageContaining("Commit id must not be null");

            UUID missing = UUID.randomUUID();
            assertThatThrownBy(() -> graph.getCommit(missing))
                    .isInstanceOf(InvalidCommitGraphException.class)
                    .hasMessageContaining("Commit not found in graph");
        }
    }
}
