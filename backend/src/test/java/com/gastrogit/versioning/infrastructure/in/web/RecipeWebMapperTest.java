package com.gastrogit.versioning.infrastructure.in.web;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.gastrogit.api.generated.model.WebCookingMetadata;
import com.gastrogit.api.generated.model.WebCookingStep;
import com.gastrogit.api.generated.model.WebCreateRecipeRequest;
import com.gastrogit.api.generated.model.WebDifficulty;
import com.gastrogit.api.generated.model.WebMediaRef;
import com.gastrogit.api.generated.model.WebQuantity;
import com.gastrogit.api.generated.model.WebRecipeDetailResponse;
import com.gastrogit.api.generated.model.WebRecipeIngredient;
import com.gastrogit.api.generated.model.WebRecipePageResponse;
import com.gastrogit.api.generated.model.WebRecipeSnapshot;
import com.gastrogit.api.generated.model.WebRecipeVisibility;
import com.gastrogit.api.generated.model.WebTemperature;
import com.gastrogit.api.generated.model.WebTemperatureUnit;
import com.gastrogit.kitchen.domain.exception.InvalidRecipeSnapshotException;
import com.gastrogit.kitchen.domain.model.CookingMetadata;
import com.gastrogit.kitchen.domain.model.CookingStep;
import com.gastrogit.kitchen.domain.model.Difficulty;
import com.gastrogit.kitchen.domain.model.IngredientSlug;
import com.gastrogit.kitchen.domain.model.MeasuredQuantity;
import com.gastrogit.kitchen.domain.model.MediaRef;
import com.gastrogit.kitchen.domain.model.Quantity;
import com.gastrogit.kitchen.domain.model.RecipeIngredient;
import com.gastrogit.kitchen.domain.model.RecipeSnapshot;
import com.gastrogit.kitchen.domain.model.StepId;
import com.gastrogit.kitchen.domain.model.TemperatureUnit;
import com.gastrogit.kitchen.domain.model.Unit;
import com.gastrogit.kitchen.domain.model.UnmeasuredQuantity;
import com.gastrogit.media.domain.model.SignedMediaUrl;
import com.gastrogit.versioning.application.port.in.CreateRecipePort.CreateRecipeCommand;
import com.gastrogit.versioning.application.port.in.CreateRecipePort.RecipeDetailView;
import com.gastrogit.versioning.application.port.in.ListRecipesPort.RecipePage;
import com.gastrogit.versioning.application.port.in.ListRecipesPort.RecipeSummaryView;
import com.gastrogit.versioning.domain.model.Branch;
import com.gastrogit.versioning.domain.model.BranchName;
import com.gastrogit.versioning.domain.model.Commit;
import com.gastrogit.versioning.domain.model.CommitHash;
import com.gastrogit.versioning.domain.model.Recipe;
import com.gastrogit.versioning.domain.model.RecipeVisibility;
import java.math.BigDecimal;
import java.net.URI;
import java.time.Instant;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

class RecipeWebMapperTest {

    private final RecipeWebMapper mapper = new RecipeWebMapper();

    @Test
    @DisplayName("Should map complete Carbonara WebRecipeSnapshot to domain RecipeSnapshot")
    void shouldMapCompleteCarbonaraWebRecipeSnapshotToDomain() {
        WebRecipeIngredient spaghetti = new WebRecipeIngredient(
                        "Spaghetti", new WebQuantity("g").amount(new BigDecimal("320")))
                .slug("spaghetti")
                .optional(false)
                .anchor(true);

        WebRecipeIngredient guanciale = new WebRecipeIngredient(
                        "Guanciale", new WebQuantity("g").amount(new BigDecimal("100")))
                .slug("guanciale")
                .preparation("cut into thick strips")
                .optional(false)
                .anchor(false);

        WebRecipeIngredient pecorino = new WebRecipeIngredient(
                        "Pecorino Romano", new WebQuantity("g").amount(new BigDecimal("50")))
                .slug("pecorino-romano")
                .preparation("finely grated")
                .optional(false)
                .anchor(false);

        WebRecipeIngredient egg = new WebRecipeIngredient(
                        "Whole Egg", new WebQuantity("unit").amount(new BigDecimal("1")))
                .slug("whole-egg")
                .optional(false)
                .anchor(false);

        WebRecipeIngredient pepper = new WebRecipeIngredient("Black Pepper", new WebQuantity("to_taste"))
                .preparation("freshly cracked")
                .optional(false)
                .anchor(false);

        WebCookingStep step1 =
                new WebCookingStep("crisp-guanciale", 1, "Crisp guanciale strips in skillet").durationSeconds(480);

        WebCookingStep step2 = new WebCookingStep(
                        "whisk-sabayon", 2, "Whisk whole egg, yolks, pecorino and black pepper")
                .durationSeconds(120);

        WebCookingStep step3 = new WebCookingStep("emulsify-pasta", 3, "Boil spaghetti al dente, toss with egg mixture")
                .durationSeconds(300)
                .temperature(new WebTemperature(100, WebTemperatureUnit.C));

        WebCookingMetadata metadata =
                new WebCookingMetadata(4, 10, 15, WebDifficulty.MEDIUM).notes("Authentic Roman Carbonara, no cream");

        WebRecipeSnapshot webSnapshot = new WebRecipeSnapshot(
                List.of(spaghetti, guanciale, pecorino, egg, pepper), List.of(step1, step2, step3), metadata);

        RecipeSnapshot domain = mapper.toDomain(webSnapshot);

        assertThat(domain).isNotNull();
        assertThat(domain.getIngredients()).hasSize(5);

        RecipeIngredient first = domain.getIngredients().get(0);
        assertThat(first.getSlug().getValue()).isEqualTo("spaghetti");
        assertThat(first.getName()).isEqualTo("Spaghetti");
        assertThat(first.isAnchor()).isTrue();
        assertThat(first.isOptional()).isFalse();
        assertThat(first.getQuantity()).isInstanceOf(MeasuredQuantity.class);
        assertThat(((MeasuredQuantity) first.getQuantity()).getAmount()).isEqualByComparingTo(new BigDecimal("320"));
        assertThat(first.getQuantity().getUnit()).isEqualTo(Unit.GRAM);

        RecipeIngredient fifth = domain.getIngredients().get(4);
        assertThat(fifth.getSlug().getValue()).isEqualTo("black-pepper");
        assertThat(fifth.getName()).isEqualTo("Black Pepper");
        assertThat(fifth.getPreparation()).isEqualTo("freshly cracked");
        assertThat(fifth.getQuantity()).isInstanceOf(UnmeasuredQuantity.class);
        assertThat(fifth.getQuantity().getUnit()).isEqualTo(Unit.TO_TASTE);

        assertThat(domain.getSteps()).hasSize(3);
        CookingStep domainStep3 = domain.getSteps().get(2);
        assertThat(domainStep3.getId().getValue()).isEqualTo("emulsify-pasta");
        assertThat(domainStep3.getStepNumber()).isEqualTo(3);
        assertThat(domainStep3.getInstruction()).isEqualTo("Boil spaghetti al dente, toss with egg mixture");
        assertThat(domainStep3.getDurationSeconds()).isEqualTo(300);
        assertThat(domainStep3.getTemperature()).isNotNull();
        assertThat(domainStep3.getTemperature().getDegrees()).isEqualTo(100);
        assertThat(domainStep3.getTemperature().getUnit()).isEqualTo(TemperatureUnit.CELSIUS);

        assertThat(domain.getMetadata()).isNotNull();
        assertThat(domain.getMetadata().getServings()).isEqualTo(4);
        assertThat(domain.getMetadata().getPrepTimeMinutes()).isEqualTo(10);
        assertThat(domain.getMetadata().getCookTimeMinutes()).isEqualTo(15);
        assertThat(domain.getMetadata().getDifficulty()).isEqualTo(Difficulty.MEDIUM);
        assertThat(domain.getMetadata().getNotes()).isEqualTo("Authentic Roman Carbonara, no cream");
    }

    @Test
    @DisplayName("Should map WebCreateRecipeRequest to CreateRecipeCommand")
    void shouldMapWebCreateRecipeRequestToCommand() {
        UUID ownerId = UUID.randomUUID();
        WebRecipeIngredient ingredient = new WebRecipeIngredient("Salt", new WebQuantity("to_taste"));
        WebCookingStep step = new WebCookingStep("step-1", 1, "Boil water");
        WebCookingMetadata metadata = new WebCookingMetadata(2, 5, 10, WebDifficulty.EASY);
        WebRecipeSnapshot snapshot = new WebRecipeSnapshot(List.of(ingredient), List.of(step), metadata);

        WebCreateRecipeRequest request = new WebCreateRecipeRequest("Pasta", WebRecipeVisibility.PUBLIC, snapshot)
                .description("Simple pasta")
                .initialCommitMessage("First commit");

        CreateRecipeCommand command = mapper.toCommand(ownerId, request);

        assertThat(command).isNotNull();
        assertThat(command.ownerId()).isEqualTo(ownerId);
        assertThat(command.name()).isEqualTo("Pasta");
        assertThat(command.description()).isEqualTo("Simple pasta");
        assertThat(command.visibility()).isEqualTo(RecipeVisibility.PUBLIC);
        assertThat(command.initialCommitMessage()).isEqualTo("First commit");
        assertThat(command.initialSnapshot()).isNotNull();
        assertThat(command.initialSnapshot().getIngredients()).hasSize(1);
    }

    @Test
    @DisplayName("Should map RecipeDetailView to WebRecipeDetailResponse with all fields and UTC timestamps")
    void shouldMapRecipeDetailViewToWebRecipeDetailResponse() {
        UUID recipeId = UUID.randomUUID();
        UUID ownerId = UUID.randomUUID();
        UUID branchId = UUID.randomUUID();
        UUID commitId = UUID.randomUUID();
        Instant createdAt = Instant.parse("2026-10-26T20:00:00Z");

        Recipe recipe = Recipe.builder()
                .id(recipeId)
                .ownerId(ownerId)
                .name("Carbonara Clásica")
                .description("Roman pasta")
                .visibility(RecipeVisibility.PUBLIC)
                .defaultBranchId(branchId)
                .createdAt(createdAt)
                .build();

        Branch branch = Branch.builder()
                .id(branchId)
                .recipeId(recipeId)
                .name(BranchName.of("main"))
                .headCommitId(commitId)
                .createdAt(createdAt)
                .build();

        RecipeSnapshot snapshot = RecipeSnapshot.builder()
                .ingredients(List.of(RecipeIngredient.builder()
                        .name("Egg")
                        .quantity(Quantity.of(1, Unit.UNIT))
                        .build()))
                .steps(List.of(CookingStep.builder()
                        .id(StepId.of("step-1"))
                        .stepNumber(1)
                        .instruction("Cook")
                        .build()))
                .metadata(CookingMetadata.builder()
                        .servings(2)
                        .prepTimeMinutes(5)
                        .cookTimeMinutes(10)
                        .difficulty(Difficulty.EASY)
                        .build())
                .build();

        Commit commit = Commit.builder()
                .id(commitId)
                .recipeId(recipeId)
                .authorId(ownerId)
                .hash(CommitHash.of("0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"))
                .message("Initial commit")
                .snapshot(snapshot)
                .createdAt(createdAt)
                .build();

        RecipeDetailView view = new RecipeDetailView(recipe, "chefoscar", branch, commit);

        WebRecipeDetailResponse response = mapper.toRecipeDetailResponse(view);

        assertThat(response).isNotNull();
        assertThat(response.getId()).isEqualTo(recipeId);
        assertThat(response.getOwnerId()).isEqualTo(ownerId);
        assertThat(response.getOwnerHandle()).isEqualTo("chefoscar");
        assertThat(response.getName()).isEqualTo("Carbonara Clásica");
        assertThat(response.getSlug()).isEqualTo("carbonara-clasica");
        assertThat(response.getDescription()).isEqualTo("Roman pasta");
        assertThat(response.getVisibility()).isEqualTo(WebRecipeVisibility.PUBLIC);
        assertThat(response.getDefaultBranchId()).isEqualTo(branchId);
        assertThat(response.getDefaultBranchName()).isEqualTo("main");
        assertThat(response.getCreatedAt()).isEqualTo(createdAt.atOffset(ZoneOffset.UTC));

        assertThat(response.getHeadCommit()).isNotNull();
        assertThat(response.getHeadCommit().getId()).isEqualTo(commitId);
        assertThat(response.getHeadCommit().getRecipeId()).isEqualTo(recipeId);
        assertThat(response.getHeadCommit().getAuthorId()).isEqualTo(ownerId);
        assertThat(response.getHeadCommit().getParentId()).isNull();
        assertThat(response.getHeadCommit().getMergeParentId()).isNull();
        assertThat(response.getHeadCommit().getCommitHash())
                .isEqualTo("0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef");
        assertThat(response.getHeadCommit().getMessage()).isEqualTo("Initial commit");
        assertThat(response.getHeadCommit().getCreatedAt()).isEqualTo(createdAt.atOffset(ZoneOffset.UTC));
    }

    @Test
    @DisplayName("Should map RecipePage to WebRecipePageResponse")
    void shouldMapRecipePageToWebRecipePageResponse() {
        UUID recipeId = UUID.randomUUID();
        UUID ownerId = UUID.randomUUID();
        UUID branchId = UUID.randomUUID();
        Instant createdAt = Instant.parse("2026-10-26T21:00:00Z");

        Recipe recipe = Recipe.builder()
                .id(recipeId)
                .ownerId(ownerId)
                .name("Tiramisu")
                .description("Coffee dessert")
                .visibility(RecipeVisibility.PRIVATE)
                .defaultBranchId(branchId)
                .createdAt(createdAt)
                .build();

        RecipeSummaryView summary = new RecipeSummaryView(recipe, "chefoscar");
        RecipePage page = new RecipePage(List.of(summary), "nextCursor123", true);

        WebRecipePageResponse response = mapper.toRecipePageResponse(page);

        assertThat(response).isNotNull();
        assertThat(response.getNextCursor()).isEqualTo("nextCursor123");
        assertThat(response.getHasMore()).isTrue();
        assertThat(response.getItems()).hasSize(1);

        var item = response.getItems().get(0);
        assertThat(item.getId()).isEqualTo(recipeId);
        assertThat(item.getOwnerId()).isEqualTo(ownerId);
        assertThat(item.getOwnerHandle()).isEqualTo("chefoscar");
        assertThat(item.getName()).isEqualTo("Tiramisu");
        assertThat(item.getSlug()).isEqualTo("tiramisu");
        assertThat(item.getDescription()).isEqualTo("Coffee dessert");
        assertThat(item.getVisibility()).isEqualTo(WebRecipeVisibility.PRIVATE);
        assertThat(item.getDefaultBranchId()).isEqualTo(branchId);
        assertThat(item.getCreatedAt()).isEqualTo(createdAt.atOffset(ZoneOffset.UTC));
    }

    @Test
    @DisplayName("Should map WebRecipeVisibility to domain RecipeVisibility")
    void shouldMapRecipeVisibilityToDomain() {
        assertThat(mapper.toDomain(WebRecipeVisibility.PUBLIC)).isEqualTo(RecipeVisibility.PUBLIC);
        assertThat(mapper.toDomain(WebRecipeVisibility.PRIVATE)).isEqualTo(RecipeVisibility.PRIVATE);
        assertThat(mapper.toDomain((WebRecipeVisibility) null)).isNull();
    }

    @Test
    @DisplayName("Should throw InvalidRecipeSnapshotException when WebRecipeSnapshot is null")
    void shouldThrowWhenSnapshotIsNull() {
        assertThatThrownBy(() -> mapper.toDomain((WebRecipeSnapshot) null))
                .isInstanceOf(InvalidRecipeSnapshotException.class)
                .hasMessageContaining("Recipe snapshot must not be null");
    }

    @Test
    @DisplayName("Should throw InvalidRecipeSnapshotException when ingredient quantity is null")
    void shouldThrowWhenIngredientQuantityIsNull() {
        WebRecipeIngredient ingredient = new WebRecipeIngredient("Salt", null);
        WebRecipeSnapshot snapshot = new WebRecipeSnapshot(List.of(ingredient), List.of(), null);

        assertThatThrownBy(() -> mapper.toDomain(snapshot))
                .isInstanceOf(InvalidRecipeSnapshotException.class)
                .hasMessageContaining("Ingredient quantity and unit must not be null or blank");
    }

    @Test
    @DisplayName("Should throw InvalidRecipeSnapshotException when ingredient quantity unit is null or blank")
    void shouldThrowWhenIngredientQuantityUnitIsNullOrBlank() {
        WebRecipeIngredient ingredientNullUnit = new WebRecipeIngredient("Salt", new WebQuantity(null));
        WebRecipeSnapshot snapshotNullUnit = new WebRecipeSnapshot(List.of(ingredientNullUnit), List.of(), null);

        assertThatThrownBy(() -> mapper.toDomain(snapshotNullUnit))
                .isInstanceOf(InvalidRecipeSnapshotException.class)
                .hasMessageContaining("Ingredient quantity and unit must not be null or blank");

        WebRecipeIngredient ingredientBlankUnit = new WebRecipeIngredient("Salt", new WebQuantity("   "));
        WebRecipeSnapshot snapshotBlankUnit = new WebRecipeSnapshot(List.of(ingredientBlankUnit), List.of(), null);

        assertThatThrownBy(() -> mapper.toDomain(snapshotBlankUnit))
                .isInstanceOf(InvalidRecipeSnapshotException.class)
                .hasMessageContaining("Ingredient quantity and unit must not be null or blank");
    }

    @Test
    @DisplayName("Should set temperature to null when temperature degrees is null")
    void shouldSetTemperatureToNullWhenDegreesIsNull() {
        WebRecipeIngredient ingredient = new WebRecipeIngredient("Salt", new WebQuantity("to_taste"));
        WebCookingStep step =
                new WebCookingStep("step-1", 1, "Simmer").temperature(new WebTemperature(null, WebTemperatureUnit.C));
        WebCookingMetadata metadata = new WebCookingMetadata(2, 5, 10, WebDifficulty.EASY);
        WebRecipeSnapshot snapshot = new WebRecipeSnapshot(List.of(ingredient), List.of(step), metadata);

        RecipeSnapshot domain = mapper.toDomain(snapshot);

        assertThat(domain.getSteps()).hasSize(1);
        assertThat(domain.getSteps().get(0).getTemperature()).isNull();
    }

    @Test
    @DisplayName("Should pass initialCommitMessage directly in toCommand without defaulting")
    void shouldPassInitialCommitMessageDirectlyInToCommand() {
        UUID ownerId = UUID.randomUUID();
        WebRecipeIngredient ingredient = new WebRecipeIngredient("Salt", new WebQuantity("to_taste"));
        WebCookingStep step = new WebCookingStep("step-1", 1, "Boil water");
        WebCookingMetadata metadata = new WebCookingMetadata(2, 5, 10, WebDifficulty.EASY);
        WebRecipeSnapshot snapshot = new WebRecipeSnapshot(List.of(ingredient), List.of(step), metadata);
        WebCreateRecipeRequest request =
                new WebCreateRecipeRequest("Soup", WebRecipeVisibility.PUBLIC, snapshot).initialCommitMessage(null);

        CreateRecipeCommand command = mapper.toCommand(ownerId, request);

        assertThat(command).isNotNull();
        assertThat(command.initialCommitMessage()).isNull();
    }

    @Test
    @DisplayName("Should map domain RecipeSnapshot to WebRecipeSnapshot")
    void shouldMapDomainSnapshotToWebSnapshot() {
        RecipeIngredient ingredient = RecipeIngredient.builder()
                .slug(IngredientSlug.of("guanciale"))
                .name("Guanciale")
                .quantity(Quantity.of("150", Unit.GRAM))
                .preparation("diced")
                .optional(false)
                .anchor(true)
                .build();
        CookingStep step = CookingStep.builder()
                .id(StepId.of("step-1"))
                .stepNumber(1)
                .instruction("Brown guanciale")
                .durationSeconds(360)
                .temperature(com.gastrogit.kitchen.domain.model.Temperature.of(160, TemperatureUnit.CELSIUS))
                .build();
        CookingMetadata metadata = CookingMetadata.builder()
                .servings(4)
                .prepTimeMinutes(10)
                .cookTimeMinutes(15)
                .difficulty(Difficulty.EASY)
                .notes("Delicious")
                .build();
        RecipeSnapshot domain = new RecipeSnapshot(List.of(ingredient), List.of(step), metadata);

        WebRecipeSnapshot web = mapper.toSnapshotResponse(domain);

        assertThat(web).isNotNull();
        assertThat(web.getIngredients()).hasSize(1);
        assertThat(web.getIngredients().get(0).getName()).isEqualTo("Guanciale");
        assertThat(web.getIngredients().get(0).getQuantity().getUnit()).isEqualTo("g");
        assertThat(web.getIngredients().get(0).getQuantity().getAmount()).isEqualTo(new BigDecimal("150"));
        assertThat(web.getIngredients().get(0).getAnchor()).isTrue();
        assertThat(web.getSteps()).hasSize(1);
        assertThat(web.getSteps().get(0).getInstruction()).isEqualTo("Brown guanciale");
        assertThat(web.getSteps().get(0).getTemperature().getDegrees()).isEqualTo(160);
        assertThat(web.getSteps().get(0).getTemperature().getUnit()).isEqualTo(WebTemperatureUnit.C);
        assertThat(web.getMetadata().getServings()).isEqualTo(4);
        assertThat(web.getMetadata().getDifficulty()).isEqualTo(WebDifficulty.EASY);
    }

    @Test
    @DisplayName("Should map domain Commit to WebCommitDetailResponse")
    void shouldMapCommitToWebCommitDetailResponse() {
        UUID commitId = UUID.randomUUID();
        UUID recipeId = UUID.randomUUID();
        UUID authorId = UUID.randomUUID();
        UUID parentId = UUID.randomUUID();
        Instant now = Instant.parse("2026-10-27T12:00:00Z");

        RecipeIngredient ingredient = RecipeIngredient.builder()
                .slug(IngredientSlug.of("salt"))
                .name("Salt")
                .quantity(Quantity.of("1", Unit.TEASPOON))
                .build();
        CookingStep step = CookingStep.builder()
                .id(StepId.of("step-1"))
                .stepNumber(1)
                .instruction("Season")
                .build();
        CookingMetadata metadata = CookingMetadata.builder()
                .servings(2)
                .prepTimeMinutes(1)
                .cookTimeMinutes(2)
                .difficulty(Difficulty.EASY)
                .build();
        RecipeSnapshot snapshot = new RecipeSnapshot(List.of(ingredient), List.of(step), metadata);

        Commit commit = Commit.builder()
                .id(commitId)
                .recipeId(recipeId)
                .authorId(authorId)
                .parentId(parentId)
                .mergeParentId(null)
                .hash(CommitHash.calculate(snapshot, null, null))
                .message("Test commit")
                .snapshot(snapshot)
                .createdAt(now)
                .build();

        var response = mapper.toCommitDetailResponse(commit);

        assertThat(response).isNotNull();
        assertThat(response.getId()).isEqualTo(commitId);
        assertThat(response.getRecipeId()).isEqualTo(recipeId);
        assertThat(response.getAuthorId()).isEqualTo(authorId);
        assertThat(response.getParentId()).isEqualTo(parentId);
        assertThat(response.getMergeParentId()).isNull();
        assertThat(response.getCommitHash()).isEqualTo(commit.getHash().getValue());
        assertThat(response.getMessage()).isEqualTo("Test commit");
        assertThat(response.getCreatedAt()).isEqualTo(now.atOffset(ZoneOffset.UTC));
        assertThat(response.getSnapshot()).isNotNull();
    }

    @Test
    @DisplayName("Should map domain Branch to WebBranchResponse")
    void shouldMapBranchToWebBranchResponse() {
        UUID branchId = UUID.randomUUID();
        UUID recipeId = UUID.randomUUID();
        UUID headCommitId = UUID.randomUUID();
        Instant now = Instant.parse("2026-10-27T12:00:00Z");

        Branch branch = Branch.builder()
                .id(branchId)
                .recipeId(recipeId)
                .name(BranchName.of("exp/pepper"))
                .headCommitId(headCommitId)
                .createdAt(now)
                .build();

        var response = mapper.toBranchResponse(branch);

        assertThat(response).isNotNull();
        assertThat(response.getId()).isEqualTo(branchId);
        assertThat(response.getRecipeId()).isEqualTo(recipeId);
        assertThat(response.getName()).isEqualTo("exp/pepper");
        assertThat(response.getHeadCommitId()).isEqualTo(headCommitId);
        assertThat(response.getCreatedAt()).isEqualTo(now.atOffset(ZoneOffset.UTC));
    }

    @Test
    void shouldIgnoreUntrustedSha256WidthHeightUrlOnInputMediaRef() {
        UUID coverId = UUID.randomUUID();
        UUID stepPhotoId = UUID.randomUUID();
        String forgedSha = "f".repeat(64);

        WebMediaRef forgedCover = new WebMediaRef(coverId)
                .sha256(forgedSha)
                .width(1234)
                .height(987)
                .altText("  Final   dish ")
                .url(URI.create("https://evil.example.com/cover.webp"))
                .expiresAt(OffsetDateTime.parse("2030-01-01T00:00:00Z"));
        WebMediaRef forgedStepPhoto = new WebMediaRef(stepPhotoId)
                .sha256(forgedSha)
                .width(500)
                .height(400)
                .altText("Mixing eggs")
                .url(URI.create("https://evil.example.com/step.webp"));

        WebRecipeIngredient ingredient = new WebRecipeIngredient("Egg", new WebQuantity("unit").amount(BigDecimal.ONE));
        WebCookingStep step = new WebCookingStep("step-1", 1, "Mix eggs").photo(forgedStepPhoto);
        WebCookingMetadata metadata = new WebCookingMetadata(2, 5, 10, WebDifficulty.EASY);
        WebRecipeSnapshot webSnapshot =
                new WebRecipeSnapshot(List.of(ingredient), List.of(step), metadata).coverPhoto(forgedCover);

        RecipeSnapshot domain = mapper.toDomain(webSnapshot);

        assertThat(domain.getCoverPhoto()).isEqualTo(MediaRef.forReference(coverId, "Final dish"));
        assertThat(domain.getCoverPhoto().getSha256()).isNull();
        assertThat(domain.getCoverPhoto().getWidth()).isNull();
        assertThat(domain.getCoverPhoto().getHeight()).isNull();
        assertThat(domain.getSteps().get(0).getPhoto()).isEqualTo(MediaRef.forReference(stepPhotoId, "Mixing eggs"));
        assertThat(domain.getSteps().get(0).getPhoto().getSha256()).isNull();
    }

    @Test
    void shouldPopulateSignedUrlAndExpiresAtWhenPresentAndNullWhenMissing() {
        UUID coverId = UUID.randomUUID();
        UUID deletedStepPhotoId = UUID.randomUUID();
        UUID avatarId = UUID.randomUUID();
        String coverSha = "a".repeat(64);
        String stepSha = "b".repeat(64);
        Instant expiresAt = Instant.parse("2026-12-26T22:00:00Z");

        MediaRef coverPhoto = new MediaRef(coverId, coverSha, 1600, 900, "Hero shot");
        MediaRef deletedStepPhoto = new MediaRef(deletedStepPhotoId, stepSha, 800, 600, "Deleted step");
        RecipeSnapshot snapshot = RecipeSnapshot.builder()
                .ingredients(List.of(RecipeIngredient.builder()
                        .name("Egg")
                        .quantity(Quantity.of(1, Unit.UNIT))
                        .build()))
                .steps(List.of(CookingStep.builder()
                        .id(StepId.of("step-1"))
                        .stepNumber(1)
                        .instruction("Whisk")
                        .photo(deletedStepPhoto)
                        .build()))
                .metadata(CookingMetadata.builder()
                        .servings(2)
                        .prepTimeMinutes(5)
                        .cookTimeMinutes(5)
                        .difficulty(Difficulty.EASY)
                        .build())
                .coverPhoto(coverPhoto)
                .build();

        Map<UUID, SignedMediaUrl> signedUrls = Map.of(
                coverId, new SignedMediaUrl("https://cdn.example.com/cover.webp", expiresAt),
                avatarId, new SignedMediaUrl("https://cdn.example.com/avatar.webp", expiresAt));

        WebRecipeSnapshot webSnapshot = mapper.toSnapshotResponse(snapshot, signedUrls);

        assertThat(webSnapshot.getCoverPhoto().getMediaId()).isEqualTo(coverId);
        assertThat(webSnapshot.getCoverPhoto().getSha256()).isEqualTo(coverSha);
        assertThat(webSnapshot.getCoverPhoto().getWidth()).isEqualTo(1600);
        assertThat(webSnapshot.getCoverPhoto().getHeight()).isEqualTo(900);
        assertThat(webSnapshot.getCoverPhoto().getAltText()).isEqualTo("Hero shot");
        assertThat(webSnapshot.getCoverPhoto().getUrl()).isEqualTo(URI.create("https://cdn.example.com/cover.webp"));
        assertThat(webSnapshot.getCoverPhoto().getExpiresAt()).isEqualTo(expiresAt.atOffset(ZoneOffset.UTC));

        WebMediaRef stepWebPhoto = webSnapshot.getSteps().get(0).getPhoto();
        assertThat(stepWebPhoto.getMediaId()).isEqualTo(deletedStepPhotoId);
        assertThat(stepWebPhoto.getSha256()).isEqualTo(stepSha);
        assertThat(stepWebPhoto.getUrl()).isNull();
        assertThat(stepWebPhoto.getExpiresAt()).isNull();

        Recipe recipe = Recipe.builder()
                .id(UUID.randomUUID())
                .ownerId(UUID.randomUUID())
                .name("Pasta")
                .visibility(RecipeVisibility.PUBLIC)
                .defaultBranchId(UUID.randomUUID())
                .createdAt(Instant.parse("2026-10-26T20:00:00Z"))
                .build();
        RecipeSummaryView summaryWithAvatar = new RecipeSummaryView(recipe, "oscar", coverPhoto, avatarId, signedUrls);
        var summaryResponse = mapper.toRecipeSummaryResponse(summaryWithAvatar);
        assertThat(summaryResponse.getCoverPhoto().getUrl())
                .isEqualTo(URI.create("https://cdn.example.com/cover.webp"));
        assertThat(summaryResponse.getOwnerAvatar().getMediaId()).isEqualTo(avatarId);
        assertThat(summaryResponse.getOwnerAvatar().getUrl())
                .isEqualTo(URI.create("https://cdn.example.com/avatar.webp"));

        RecipeSummaryView summaryMissingAvatarUrl =
                new RecipeSummaryView(recipe, "oscar", coverPhoto, avatarId, Map.of());
        var summaryResponseMissing = mapper.toRecipeSummaryResponse(summaryMissingAvatarUrl);
        assertThat(summaryResponseMissing.getOwnerAvatar()).isNull();
        assertThat(summaryResponseMissing.getCoverPhoto().getUrl()).isNull();

        Branch branch = Branch.builder()
                .id(recipe.getDefaultBranchId())
                .recipeId(recipe.getId())
                .name(BranchName.MAIN)
                .headCommitId(UUID.randomUUID())
                .createdAt(recipe.getCreatedAt())
                .build();
        Commit headCommit = Commit.createRoot(
                branch.getHeadCommitId(),
                recipe.getId(),
                recipe.getOwnerId(),
                "Initial",
                snapshot,
                recipe.getCreatedAt());

        RecipeDetailView detailWithMedia =
                new RecipeDetailView(recipe, "oscar", branch, headCommit, coverPhoto, avatarId, signedUrls);
        WebRecipeDetailResponse detailResponse = mapper.toRecipeDetailResponse(detailWithMedia);
        assertThat(detailResponse.getCoverPhoto().getMediaId()).isEqualTo(coverId);
        assertThat(detailResponse.getCoverPhoto().getUrl()).isEqualTo(URI.create("https://cdn.example.com/cover.webp"));
        assertThat(detailResponse.getCoverPhoto().getExpiresAt()).isEqualTo(expiresAt.atOffset(ZoneOffset.UTC));
        assertThat(detailResponse.getOwnerAvatar().getMediaId()).isEqualTo(avatarId);
        assertThat(detailResponse.getOwnerAvatar().getUrl())
                .isEqualTo(URI.create("https://cdn.example.com/avatar.webp"));

        RecipeDetailView detailMissingMediaUrls =
                new RecipeDetailView(recipe, "oscar", branch, headCommit, coverPhoto, avatarId, Map.of());
        WebRecipeDetailResponse detailResponseMissing = mapper.toRecipeDetailResponse(detailMissingMediaUrls);
        assertThat(detailResponseMissing.getOwnerAvatar()).isNull();
        assertThat(detailResponseMissing.getCoverPhoto().getMediaId()).isEqualTo(coverId);
        assertThat(detailResponseMissing.getCoverPhoto().getUrl()).isNull();
        assertThat(detailResponseMissing.getCoverPhoto().getExpiresAt()).isNull();
    }
}
