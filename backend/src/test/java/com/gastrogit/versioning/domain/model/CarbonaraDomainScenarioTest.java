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
import com.gastrogit.versioning.domain.exception.InvalidBranchException;
import com.gastrogit.versioning.domain.exception.NonFastForwardException;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

/**
 * Phase 1 Exit Criteria Scenario Test: The complete Carbonara storyline from plan.md.
 */
class CarbonaraDomainScenarioTest {

    @Test
    @DisplayName("End-to-end Carbonara pure domain lifecycle scenario")
    void completeCarbonaraDomainStoryline() {
        // -------------------------------------------------------------------------
        // 1. Chef Oscar creates Recipe "Carbonara Clásica" (PUBLIC)
        // -------------------------------------------------------------------------
        UUID recipeId = UUID.randomUUID();
        UUID oscarId = UUID.randomUUID();
        Instant t0 = Instant.parse("2026-10-21T18:00:00Z");

        Recipe recipe = Recipe.builder()
                .id(recipeId)
                .ownerId(oscarId)
                .name("Carbonara Clásica")
                .description("Authentic Roman Carbonara with guanciale, pecorino and egg emulsion")
                .visibility(RecipeVisibility.PUBLIC)
                .createdAt(t0)
                .build();

        assertThat(recipe.getSlug().getValue()).isEqualTo("carbonara-clasica");
        assertThat(recipe.isPublic()).isTrue();
        assertThat(recipe.isOwnedBy(oscarId)).isTrue();
        assertThat(recipe.getDefaultBranchId()).isNull();

        // -------------------------------------------------------------------------
        // 2. Creates root commit c1 with base Carbonara snapshot:
        //    Spaghetti 320g [anchor], Guanciale 100g, Pecorino Romano 50g,
        //    Whole Egg 1 unit, Egg Yolk 3 unit, Black Pepper to_taste, 3 steps.
        //    Binds default branch main (recipe.withDefaultBranchId(main.getId())).
        // -------------------------------------------------------------------------
        RecipeIngredient spaghetti = RecipeIngredient.builder()
                .name("Spaghetti")
                .quantity(Quantity.of(320, Unit.GRAM))
                .anchor(true)
                .build();

        RecipeIngredient guanciale100g = RecipeIngredient.builder()
                .name("Guanciale")
                .quantity(Quantity.of(100, Unit.GRAM))
                .preparation("cut into thick strips")
                .build();

        RecipeIngredient pecorino50g = RecipeIngredient.builder()
                .name("Pecorino Romano")
                .quantity(Quantity.of(50, Unit.GRAM))
                .preparation("finely grated")
                .build();

        RecipeIngredient wholeEgg1 = RecipeIngredient.builder()
                .name("Whole Egg")
                .quantity(Quantity.of(1, Unit.UNIT))
                .build();

        RecipeIngredient eggYolk3 = RecipeIngredient.builder()
                .name("Egg Yolk")
                .quantity(Quantity.of(3, Unit.UNIT))
                .build();

        RecipeIngredient pepperToTaste = RecipeIngredient.builder()
                .name("Black Pepper")
                .quantity(Quantity.toTaste())
                .preparation("freshly cracked")
                .build();

        CookingStep step1 = CookingStep.builder()
                .id(StepId.of("crisp-guanciale"))
                .stepNumber(1)
                .instruction("Crisp guanciale strips in a skillet over medium-low heat until browned and fat renders")
                .durationSeconds(480)
                .build();

        CookingStep step2 = CookingStep.builder()
                .id(StepId.of("whisk-sabayon"))
                .stepNumber(2)
                .instruction("Whisk whole egg, yolks, grated Pecorino Romano and black pepper in a bowl into a paste")
                .durationSeconds(120)
                .build();

        CookingStep step3 = CookingStep.builder()
                .id(StepId.of("emulsify-pasta"))
                .stepNumber(3)
                .instruction(
                        "Boil spaghetti al dente, transfer to skillet with guanciale fat, then off-heat toss with egg mixture and pasta cooking water to emulsify")
                .durationSeconds(300)
                .temperature(Temperature.celsius(100))
                .build();

        CookingMetadata metadata = CookingMetadata.builder()
                .servings(4)
                .prepTimeMinutes(10)
                .cookTimeMinutes(15)
                .difficulty(Difficulty.MEDIUM)
                .notes("Traditional Roman preparation without cream or garlic")
                .build();

        RecipeSnapshot baseSnapshot = RecipeSnapshot.builder()
                .ingredients(List.of(spaghetti, guanciale100g, pecorino50g, wholeEgg1, eggYolk3, pepperToTaste))
                .steps(List.of(step1, step2, step3))
                .metadata(metadata)
                .build();

        UUID c1Id = UUID.randomUUID();
        Commit c1 = Commit.createRoot(
                c1Id,
                recipeId,
                oscarId,
                "Initial Carbonara base recipe with 100g guanciale and 1 whole egg + 3 yolks",
                baseSnapshot,
                t0.plusSeconds(300));

        UUID mainBranchId = UUID.randomUUID();
        Branch mainBranch = Branch.create(mainBranchId, recipeId, BranchName.MAIN, c1, t0.plusSeconds(300));
        recipe = recipe.withDefaultBranchId(mainBranch.getId());

        assertThat(recipe.getDefaultBranchId()).isEqualTo(mainBranch.getId());
        assertThat(mainBranch.getHeadCommitId()).isEqualTo(c1.getId());
        assertThat(c1.isRoot()).isTrue();

        // -------------------------------------------------------------------------
        // 3. Iterates on main → commit c2:
        //    "Increase Guanciale to 150g and use 4 yolks only"
        //    and advances main via main.advanceHead(c1.getId(), c2).
        // -------------------------------------------------------------------------
        RecipeIngredient guanciale150g = RecipeIngredient.builder()
                .name("Guanciale")
                .quantity(Quantity.of(150, Unit.GRAM))
                .preparation("cut into thick strips")
                .build();

        RecipeIngredient eggYolk4 = RecipeIngredient.builder()
                .name("Egg Yolk")
                .quantity(Quantity.of(4, Unit.UNIT))
                .build();

        RecipeSnapshot snapshot2 = RecipeSnapshot.builder()
                .ingredients(List.of(spaghetti, guanciale150g, pecorino50g, eggYolk4, pepperToTaste))
                .steps(List.of(step1, step2, step3))
                .metadata(metadata)
                .build();

        UUID c2Id = UUID.randomUUID();
        Instant t1 = t0.plusSeconds(3600);
        Commit c2 = Commit.createChild(
                c2Id, recipeId, oscarId, c1, "Increase Guanciale to 150g and use 4 yolks only", snapshot2, t1);

        mainBranch = mainBranch.advanceHead(c1.getId(), c2);
        assertThat(mainBranch.getHeadCommitId()).isEqualTo(c2.getId());

        // -------------------------------------------------------------------------
        // 4. Creates experimental branch exp/more-pepper from c1 and commits c3:
        //    "Toast 5g coarsely cracked black pepper in guanciale fat"
        // -------------------------------------------------------------------------
        UUID expBranchId = UUID.randomUUID();
        Instant t2 = t0.plusSeconds(7200);
        Branch expBranch = Branch.create(expBranchId, recipeId, BranchName.of("exp/more-pepper"), c1, t2);

        RecipeIngredient pepperToasted = RecipeIngredient.builder()
                .name("Black Pepper")
                .quantity(Quantity.of(5, Unit.GRAM))
                .preparation("Toast 5g coarsely cracked black pepper in guanciale fat")
                .build();

        RecipeSnapshot snapshot3 = RecipeSnapshot.builder()
                .ingredients(List.of(spaghetti, guanciale100g, pecorino50g, wholeEgg1, eggYolk3, pepperToasted))
                .steps(List.of(step1, step2, step3))
                .metadata(metadata)
                .build();

        UUID c3Id = UUID.randomUUID();
        Instant t3 = t2.plusSeconds(600);
        Commit c3 = Commit.createChild(
                c3Id, recipeId, oscarId, c1, "Toast 5g coarsely cracked black pepper in guanciale fat", snapshot3, t3);

        expBranch = expBranch.advanceHead(c1.getId(), c3);
        assertThat(expBranch.getHeadCommitId()).isEqualTo(c3.getId());

        // -------------------------------------------------------------------------
        // 5. Builds CommitGraph over [c1, c2, c3] and verifies:
        //    - firstParentHistory of main is [c2, c1] and of exp/more-pepper is [c3, c1]
        //    - findLowestCommonAncestor(c2.getId(), c3.getId()) returns c1
        //    - stale commit attempt on main with expectedHead = c1.getId() throws NonFastForwardException
        //    - main.ensureCanBeDeleted(recipe) throws InvalidBranchException,
        //      while expBranch.ensureCanBeDeleted(recipe) succeeds
        // -------------------------------------------------------------------------
        CommitGraph graph = CommitGraph.of(List.of(c1, c2, c3));

        // History traversal
        List<Commit> mainHistory = graph.firstParentHistory(mainBranch.getHeadCommitId());
        assertThat(mainHistory).containsExactly(c2, c1);

        List<Commit> expHistory = graph.firstParentHistory(expBranch.getHeadCommitId());
        assertThat(expHistory).containsExactly(c3, c1);

        // LCA
        Optional<Commit> lca = graph.findLowestCommonAncestor(c2.getId(), c3.getId());
        assertThat(lca).contains(c1);

        // Stale commit attempt on main (expectedHead = c1.getId(), but current head is c2)
        RecipeSnapshot snapshotStale = snapshot2.toBuilder()
                .metadata(metadata.toBuilder().notes("Stale branch attempt").build())
                .build();
        Commit staleCommit = Commit.createChild(
                UUID.randomUUID(),
                recipeId,
                oscarId,
                c1,
                "Stale iteration attempt",
                snapshotStale,
                t3.plusSeconds(300));

        Branch currentMainBranch = mainBranch;
        assertThatThrownBy(() -> currentMainBranch.advanceHead(c1.getId(), staleCommit))
                .isInstanceOf(NonFastForwardException.class)
                .hasMessageContaining("Branch head has moved");

        // Stale fastForward attempt on graph (expectedHead = c1.getId(), but main is already at c2)
        assertThatThrownBy(() -> graph.fastForward(currentMainBranch, c1.getId(), c2.getId()))
                .isInstanceOf(NonFastForwardException.class)
                .hasMessageContaining("Branch head has moved");

        // Default branch deletion guard
        Recipe savedRecipe = recipe;
        assertThatThrownBy(() -> currentMainBranch.ensureCanBeDeleted(savedRecipe))
                .isInstanceOf(InvalidBranchException.class)
                .hasMessageContaining("Cannot delete the default branch");

        // Experimental branch can be deleted
        expBranch.ensureCanBeDeleted(savedRecipe);
    }
}
