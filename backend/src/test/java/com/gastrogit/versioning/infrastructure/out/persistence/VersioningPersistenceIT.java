package com.gastrogit.versioning.infrastructure.out.persistence;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.gastrogit.TestcontainersConfiguration;
import com.gastrogit.kitchen.domain.model.CookingMetadata;
import com.gastrogit.kitchen.domain.model.CookingStep;
import com.gastrogit.kitchen.domain.model.Difficulty;
import com.gastrogit.kitchen.domain.model.IngredientSlug;
import com.gastrogit.kitchen.domain.model.Quantity;
import com.gastrogit.kitchen.domain.model.RecipeIngredient;
import com.gastrogit.kitchen.domain.model.RecipeSnapshot;
import com.gastrogit.kitchen.domain.model.StepId;
import com.gastrogit.kitchen.domain.model.Temperature;
import com.gastrogit.kitchen.domain.model.Unit;
import com.gastrogit.versioning.application.port.out.BranchRepository;
import com.gastrogit.versioning.application.port.out.CommitRepository;
import com.gastrogit.versioning.application.port.out.RecipeRepository;
import com.gastrogit.versioning.domain.exception.DuplicateBranchException;
import com.gastrogit.versioning.domain.exception.DuplicateRecipeException;
import com.gastrogit.versioning.domain.exception.NonFastForwardException;
import com.gastrogit.versioning.domain.model.Branch;
import com.gastrogit.versioning.domain.model.BranchName;
import com.gastrogit.versioning.domain.model.Commit;
import com.gastrogit.versioning.domain.model.CommitGraph;
import com.gastrogit.versioning.domain.model.Recipe;
import com.gastrogit.versioning.domain.model.RecipeSlug;
import com.gastrogit.versioning.domain.model.RecipeVisibility;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;
import org.springframework.jdbc.core.simple.JdbcClient;

@SpringBootTest
@Import(TestcontainersConfiguration.class)
class VersioningPersistenceIT {

    @Autowired
    private RecipeRepository recipeRepository;

    @Autowired
    private CommitRepository commitRepository;

    @Autowired
    private BranchRepository branchRepository;

    @Autowired
    private JdbcClient jdbc;

    @Test
    @DisplayName("Scenario 1: Recipe + Root Commit + main Branch persistence round-trip")
    void recipeRootCommitAndMainBranchPersistence() {
        UUID userId = UUID.randomUUID();
        insertUser(userId, "chef-" + UUID.randomUUID().toString().substring(0, 8), "Chef Alice");

        UUID recipeId = UUID.randomUUID();
        Instant t0 = Instant.parse("2026-10-24T12:00:00Z");

        Recipe recipe = Recipe.builder()
                .id(recipeId)
                .ownerId(userId)
                .name("Authentic Carbonara")
                .slug(RecipeSlug.of("authentic-carbonara"))
                .description("Traditional Roman recipe")
                .visibility(RecipeVisibility.PUBLIC)
                .defaultBranchId(null)
                .forkedFromRecipeId(null)
                .createdAt(t0)
                .build();

        recipe = recipeRepository.save(recipe);

        RecipeSnapshot snapshot = createSnapshot("100");
        UUID c1Id = UUID.randomUUID();
        Commit c1 = Commit.createRoot(c1Id, recipeId, userId, "Initial commit", snapshot, t0.plusSeconds(10));
        c1 = commitRepository.saveRoot(c1);

        UUID branchId = UUID.randomUUID();
        Branch mainBranch = Branch.create(branchId, recipeId, BranchName.MAIN, c1, t0.plusSeconds(20));
        mainBranch = branchRepository.save(mainBranch);

        recipe = recipe.withDefaultBranchId(mainBranch.getId());
        recipeRepository.save(recipe);

        // Reload all three
        Optional<Recipe> reloadedRecipe = recipeRepository.findById(recipeId);
        assertThat(reloadedRecipe).isPresent();
        assertThat(reloadedRecipe.get().getId()).isEqualTo(recipeId);
        assertThat(reloadedRecipe.get().getDefaultBranchId()).isEqualTo(mainBranch.getId());
        assertThat(reloadedRecipe.get().getSlug().getValue()).isEqualTo("authentic-carbonara");
        assertThat(reloadedRecipe.get().getVisibility()).isEqualTo(RecipeVisibility.PUBLIC);

        Optional<Commit> reloadedCommit = commitRepository.findById(c1Id);
        assertThat(reloadedCommit).isPresent();
        assertThat(reloadedCommit.get().getId()).isEqualTo(c1Id);
        assertThat(reloadedCommit.get().isRoot()).isTrue();
        assertThat(reloadedCommit.get().getHash()).isEqualTo(c1.getHash());
        assertThat(reloadedCommit.get().getSnapshot().calculateHash()).isEqualTo(snapshot.calculateHash());

        Optional<Branch> reloadedBranch = branchRepository.findById(branchId);
        assertThat(reloadedBranch).isPresent();
        assertThat(reloadedBranch.get().getId()).isEqualTo(branchId);
        assertThat(reloadedBranch.get().getName()).isEqualTo(BranchName.MAIN);
        assertThat(reloadedBranch.get().getHeadCommitId()).isEqualTo(c1Id);
    }

    @Test
    @DisplayName("Scenario 2: ltree first-parent history using GiST ancestor operator and nlevel DESC")
    void ltreeFirstParentHistory() {
        UUID userId = UUID.randomUUID();
        insertUser(userId, "chef-" + UUID.randomUUID().toString().substring(0, 8), "Chef Bob");

        UUID recipeId = UUID.randomUUID();
        Instant t0 = Instant.parse("2026-10-24T13:00:00Z");

        recipeRepository.save(Recipe.builder()
                .id(recipeId)
                .ownerId(userId)
                .name("History Test Recipe")
                .slug(RecipeSlug.of("history-test-recipe"))
                .visibility(RecipeVisibility.PUBLIC)
                .createdAt(t0)
                .build());

        // c1 root
        RecipeSnapshot s1 = createSnapshot("100");
        UUID c1Id = UUID.randomUUID();
        Commit c1 = commitRepository.saveRoot(Commit.createRoot(c1Id, recipeId, userId, "c1", s1, t0.plusSeconds(10)));

        // c2 on main (parent c1)
        RecipeSnapshot s2 = createSnapshot("150");
        UUID c2Id = UUID.randomUUID();
        Commit c2 = commitRepository.saveChild(
                Commit.createChild(c2Id, recipeId, userId, c1, "c2", s2, t0.plusSeconds(20)));

        // c3 on main (parent c2)
        RecipeSnapshot s3 = createSnapshot("200");
        UUID c3Id = UUID.randomUUID();
        Commit c3 = commitRepository.saveChild(
                Commit.createChild(c3Id, recipeId, userId, c2, "c3", s3, t0.plusSeconds(30)));

        // c4 on exp/more-pepper (parent c1)
        RecipeSnapshot s4 = createSnapshotWithPepper("lots-of-pepper");
        UUID c4Id = UUID.randomUUID();
        Commit c4 = commitRepository.saveChild(
                Commit.createChild(c4Id, recipeId, userId, c1, "c4", s4, t0.plusSeconds(40)));

        // Save branches
        branchRepository.save(Branch.create(UUID.randomUUID(), recipeId, BranchName.MAIN, c3, t0.plusSeconds(35)));
        branchRepository.save(
                Branch.create(UUID.randomUUID(), recipeId, BranchName.of("exp/more-pepper"), c4, t0.plusSeconds(45)));

        // First parent history for c3: [c3, c2, c1]
        List<Commit> history = commitRepository.findFirstParentHistory(recipeId, c3Id, 0, 10);
        assertThat(history).hasSize(3);
        assertThat(history.get(0).getId()).isEqualTo(c3Id);
        assertThat(history.get(1).getId()).isEqualTo(c2Id);
        assertThat(history.get(2).getId()).isEqualTo(c1Id);

        // Pagination test: offset 1, limit 1 should return [c2]
        List<Commit> pagedHistory = commitRepository.findFirstParentHistory(recipeId, c3Id, 1, 1);
        assertThat(pagedHistory).hasSize(1);
        assertThat(pagedHistory.get(0).getId()).isEqualTo(c2Id);

        // First parent history for c4: [c4, c1]
        List<Commit> c4History = commitRepository.findFirstParentHistory(recipeId, c4Id, 0, 10);
        assertThat(c4History).hasSize(2);
        assertThat(c4History.get(0).getId()).isEqualTo(c4Id);
        assertThat(c4History.get(1).getId()).isEqualTo(c1Id);
    }

    @Test
    @DisplayName("Scenario 3: Full DAG reload into CommitGraph and LCA calculation")
    void fullDagReloadIntoCommitGraph() {
        UUID userId = UUID.randomUUID();
        insertUser(userId, "chef-" + UUID.randomUUID().toString().substring(0, 8), "Chef Clara");

        UUID recipeId = UUID.randomUUID();
        Instant t0 = Instant.parse("2026-10-24T14:00:00Z");

        recipeRepository.save(Recipe.builder()
                .id(recipeId)
                .ownerId(userId)
                .name("DAG Test Recipe")
                .slug(RecipeSlug.of("dag-test-recipe"))
                .visibility(RecipeVisibility.PUBLIC)
                .createdAt(t0)
                .build());

        Commit c1 = commitRepository.saveRoot(Commit.createRoot(
                UUID.randomUUID(), recipeId, userId, "c1", createSnapshot("100"), t0.plusSeconds(10)));
        Commit c2 = commitRepository.saveChild(Commit.createChild(
                UUID.randomUUID(), recipeId, userId, c1, "c2", createSnapshot("150"), t0.plusSeconds(20)));
        Commit c3 = commitRepository.saveChild(Commit.createChild(
                UUID.randomUUID(), recipeId, userId, c2, "c3", createSnapshot("200"), t0.plusSeconds(30)));
        Commit c4 = commitRepository.saveChild(Commit.createChild(
                UUID.randomUUID(),
                recipeId,
                userId,
                c1,
                "c4",
                createSnapshotWithPepper("pepper-1"),
                t0.plusSeconds(40)));

        List<Commit> allCommits = commitRepository.findAllByRecipeId(recipeId);
        assertThat(allCommits).hasSize(4);

        CommitGraph graph = CommitGraph.of(allCommits);
        Optional<Commit> lca = graph.findLowestCommonAncestor(c3.getId(), c4.getId());

        assertThat(lca).isPresent();
        assertThat(lca.get().getId()).isEqualTo(c1.getId());
    }

    @Test
    @DisplayName("Scenario 4: Content-addressed commit lookup by recipe ID and hash")
    void contentAddressedCommitLookup() {
        UUID userId = UUID.randomUUID();
        insertUser(userId, "chef-" + UUID.randomUUID().toString().substring(0, 8), "Chef David");

        UUID recipeId = UUID.randomUUID();
        Instant t0 = Instant.parse("2026-10-24T15:00:00Z");

        recipeRepository.save(Recipe.builder()
                .id(recipeId)
                .ownerId(userId)
                .name("Content Addressed Recipe")
                .slug(RecipeSlug.of("content-addressed-recipe"))
                .visibility(RecipeVisibility.PUBLIC)
                .createdAt(t0)
                .build());

        Commit c1 = commitRepository.saveRoot(Commit.createRoot(
                UUID.randomUUID(), recipeId, userId, "c1", createSnapshot("100"), t0.plusSeconds(10)));
        Commit c2 = commitRepository.saveChild(Commit.createChild(
                UUID.randomUUID(), recipeId, userId, c1, "c2", createSnapshot("150"), t0.plusSeconds(20)));

        Optional<Commit> found = commitRepository.findByRecipeIdAndHash(recipeId, c2.getHash());
        assertThat(found).isPresent();
        assertThat(found.get().getId()).isEqualTo(c2.getId());
        assertThat(found.get().getHash()).isEqualTo(c2.getHash());

        // Searching in a different recipe should return empty
        Optional<Commit> notFound = commitRepository.findByRecipeIdAndHash(UUID.randomUUID(), c2.getHash());
        assertThat(notFound).isEmpty();
    }

    @Test
    @DisplayName("Scenario 5: CAS branch head update (updateHeadCas)")
    void casBranchHeadUpdate() {
        UUID userId = UUID.randomUUID();
        insertUser(userId, "chef-" + UUID.randomUUID().toString().substring(0, 8), "Chef Emma");

        UUID recipeId = UUID.randomUUID();
        Instant t0 = Instant.parse("2026-10-24T16:00:00Z");

        recipeRepository.save(Recipe.builder()
                .id(recipeId)
                .ownerId(userId)
                .name("CAS Test Recipe")
                .slug(RecipeSlug.of("cas-test-recipe"))
                .visibility(RecipeVisibility.PUBLIC)
                .createdAt(t0)
                .build());

        Commit c1 = commitRepository.saveRoot(Commit.createRoot(
                UUID.randomUUID(), recipeId, userId, "c1", createSnapshot("100"), t0.plusSeconds(10)));
        Commit c2 = commitRepository.saveChild(Commit.createChild(
                UUID.randomUUID(), recipeId, userId, c1, "c2", createSnapshot("150"), t0.plusSeconds(20)));
        Commit c3 = commitRepository.saveChild(Commit.createChild(
                UUID.randomUUID(), recipeId, userId, c2, "c3", createSnapshot("200"), t0.plusSeconds(30)));

        UUID branchId = UUID.randomUUID();
        Branch branch =
                branchRepository.save(Branch.create(branchId, recipeId, BranchName.MAIN, c1, t0.plusSeconds(15)));

        // CAS update c1 -> c2 succeeds
        Branch updatedBranch = branchRepository.updateHeadCas(branch, c1.getId(), c2.getId());
        assertThat(updatedBranch.getHeadCommitId()).isEqualTo(c2.getId());

        // Verify in DB
        Optional<Branch> inDb = branchRepository.findById(branchId);
        assertThat(inDb).isPresent();
        assertThat(inDb.get().getHeadCommitId()).isEqualTo(c2.getId());

        // Stale update (expected c1, but DB currently has c2) fails with NonFastForwardException
        assertThatThrownBy(() -> branchRepository.updateHeadCas(branch, c1.getId(), c3.getId()))
                .isInstanceOf(NonFastForwardException.class);
    }

    @Test
    @DisplayName("Constraint violations: duplicate recipe slug and duplicate branch name")
    void constraintViolationsThrowDomainExceptions() {
        UUID userId = UUID.randomUUID();
        insertUser(userId, "chef-" + UUID.randomUUID().toString().substring(0, 8), "Chef Frank");

        UUID recipe1Id = UUID.randomUUID();
        Instant t0 = Instant.parse("2026-10-24T17:00:00Z");

        recipeRepository.save(Recipe.builder()
                .id(recipe1Id)
                .ownerId(userId)
                .name("Duplicate Slug Test")
                .slug(RecipeSlug.of("same-slug"))
                .visibility(RecipeVisibility.PUBLIC)
                .createdAt(t0)
                .build());

        // Second recipe for same owner with same slug throws DuplicateRecipeException
        assertThatThrownBy(() -> recipeRepository.save(Recipe.builder()
                        .id(UUID.randomUUID())
                        .ownerId(userId)
                        .name("Another Recipe")
                        .slug(RecipeSlug.of("same-slug"))
                        .visibility(RecipeVisibility.PUBLIC)
                        .createdAt(t0)
                        .build()))
                .isInstanceOf(DuplicateRecipeException.class);

        // Branch duplicate test
        Commit root = commitRepository.saveRoot(Commit.createRoot(
                UUID.randomUUID(), recipe1Id, userId, "root", createSnapshot("100"), t0.plusSeconds(10)));
        branchRepository.save(Branch.create(UUID.randomUUID(), recipe1Id, BranchName.MAIN, root, t0.plusSeconds(15)));

        assertThatThrownBy(() -> branchRepository.save(
                        Branch.create(UUID.randomUUID(), recipe1Id, BranchName.MAIN, root, t0.plusSeconds(20))))
                .isInstanceOf(DuplicateBranchException.class);
    }

    private RecipeSnapshot createSnapshot(String guancialeAmount) {
        RecipeIngredient spaghetti = RecipeIngredient.builder()
                .slug(IngredientSlug.of("spaghetti"))
                .name("Spaghetti")
                .quantity(Quantity.of("320", Unit.GRAM))
                .anchor(true)
                .build();

        RecipeIngredient guanciale = RecipeIngredient.builder()
                .slug(IngredientSlug.of("guanciale"))
                .name("Guanciale")
                .quantity(Quantity.of(guancialeAmount, Unit.GRAM))
                .preparation("cut into thick strips")
                .build();

        CookingStep step1 = CookingStep.builder()
                .id(StepId.of("step-1"))
                .stepNumber(1)
                .instruction("Crisp guanciale in a skillet")
                .durationSeconds(480)
                .temperature(Temperature.celsius(160))
                .build();

        CookingMetadata metadata = CookingMetadata.builder()
                .servings(4)
                .prepTimeMinutes(10)
                .cookTimeMinutes(15)
                .difficulty(Difficulty.MEDIUM)
                .notes("Traditional Roman preparation")
                .build();

        return RecipeSnapshot.builder()
                .ingredients(List.of(spaghetti, guanciale))
                .steps(List.of(step1))
                .metadata(metadata)
                .build();
    }

    private RecipeSnapshot createSnapshotWithPepper(String pepperNotes) {
        RecipeIngredient spaghetti = RecipeIngredient.builder()
                .slug(IngredientSlug.of("spaghetti"))
                .name("Spaghetti")
                .quantity(Quantity.of("320", Unit.GRAM))
                .anchor(true)
                .build();

        RecipeIngredient guanciale = RecipeIngredient.builder()
                .slug(IngredientSlug.of("guanciale"))
                .name("Guanciale")
                .quantity(Quantity.of("100", Unit.GRAM))
                .build();

        RecipeIngredient pepper = RecipeIngredient.builder()
                .slug(IngredientSlug.of("black-pepper"))
                .name("Black Pepper")
                .quantity(Quantity.toTaste())
                .preparation(pepperNotes)
                .build();

        CookingStep step1 = CookingStep.builder()
                .id(StepId.of("step-1"))
                .stepNumber(1)
                .instruction("Toast black pepper and crisp guanciale")
                .durationSeconds(300)
                .build();

        CookingMetadata metadata = CookingMetadata.builder()
                .servings(4)
                .prepTimeMinutes(10)
                .cookTimeMinutes(15)
                .difficulty(Difficulty.EASY)
                .notes("More pepper experiment")
                .build();

        return RecipeSnapshot.builder()
                .ingredients(List.of(spaghetti, guanciale, pepper))
                .steps(List.of(step1))
                .metadata(metadata)
                .build();
    }

    private void insertUser(UUID id, String handle, String displayName) {
        jdbc.sql("""
                INSERT INTO users (id, handle, display_name, email, password_hash)
                VALUES (:id, :handle, :displayName, :email, '$2a$10$hashedpasswordstringforuser')
                """)
                .param("id", id)
                .param("handle", handle)
                .param("displayName", displayName)
                .param("email", handle + "@example.com")
                .update();
    }
}
