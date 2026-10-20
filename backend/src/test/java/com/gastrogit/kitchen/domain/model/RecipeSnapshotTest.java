package com.gastrogit.kitchen.domain.model;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.gastrogit.kitchen.domain.exception.InvalidRecipeSnapshotException;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

class RecipeSnapshotTest {

    private RecipeIngredient spaghetti;
    private RecipeIngredient guanciale;
    private RecipeIngredient pecorino;
    private RecipeIngredient eggYolk;
    private RecipeIngredient pepper;

    private CookingStep step1;
    private CookingStep step2;
    private CookingStep step3;

    private CookingMetadata metadata;

    @BeforeEach
    void setUp() {
        spaghetti = RecipeIngredient.builder()
                .name("Spaghetti")
                .quantity(Quantity.of(320, Unit.GRAM))
                .anchor(true)
                .build();

        guanciale = RecipeIngredient.builder()
                .name("Guanciale")
                .quantity(Quantity.of(150, Unit.GRAM))
                .preparation("cut into strips")
                .build();

        pecorino = RecipeIngredient.builder()
                .name("Pecorino Romano")
                .quantity(Quantity.of(50, Unit.GRAM))
                .preparation("finely grated")
                .build();

        eggYolk = RecipeIngredient.builder()
                .name("Egg Yolk")
                .quantity(Quantity.of(4, Unit.UNIT))
                .build();

        pepper = RecipeIngredient.builder()
                .name("Black Pepper")
                .quantity(Quantity.toTaste())
                .preparation("coarsely ground")
                .build();

        step1 = CookingStep.builder()
                .id(StepId.of("render-guanciale"))
                .stepNumber(1)
                .instruction("Crisp guanciale over medium-low heat")
                .durationSeconds(480)
                .build();

        step2 = CookingStep.builder()
                .id(StepId.of("boil-pasta"))
                .stepNumber(2)
                .instruction("Boil spaghetti in salted water")
                .durationSeconds(540)
                .temperature(Temperature.celsius(100))
                .build();

        step3 = CookingStep.builder()
                .id(StepId.of("emulsify"))
                .stepNumber(3)
                .instruction("Toss pasta off heat with rendered fat and egg-pecorino mixture")
                .build();

        metadata = CookingMetadata.builder()
                .servings(4)
                .prepTimeMinutes(10)
                .cookTimeMinutes(15)
                .difficulty(Difficulty.MEDIUM)
                .notes("Authentic Roman Carbonara")
                .build();
    }

    @Test
    @DisplayName("Creates valid Carbonara snapshot preserving authored order and calculating deterministic hash")
    void createsValidCarbonaraSnapshot() {
        List<RecipeIngredient> ingredientList = List.of(spaghetti, guanciale, pecorino, eggYolk, pepper);
        List<CookingStep> stepList = List.of(step1, step2, step3);

        RecipeSnapshot snapshot = RecipeSnapshot.builder()
                .ingredients(ingredientList)
                .steps(stepList)
                .metadata(metadata)
                .build();

        // Authored order preservation
        assertThat(snapshot.getIngredients()).containsExactly(spaghetti, guanciale, pecorino, eggYolk, pepper);
        assertThat(snapshot.getSteps()).containsExactly(step1, step2, step3);
        assertThat(snapshot.getMetadata()).isEqualTo(metadata);

        // Anchor query
        assertThat(snapshot.findAnchorIngredient()).contains(spaghetti);

        // Ingredient query by slug
        assertThat(snapshot.findIngredient(IngredientSlug.of("guanciale"))).contains(guanciale);
        assertThat(snapshot.findIngredient(IngredientSlug.of("non-existent"))).isEmpty();
        assertThat(snapshot.findIngredient(null)).isEmpty();

        // SHA-256 hash: 64 lowercase hex characters
        String hash = snapshot.calculateHash();
        assertThat(hash).matches("^[0-9a-f]{64}$");

        // Canonical string format check
        String canonical = snapshot.toCanonicalString();
        assertThat(canonical)
                .startsWith(
                        "v1\nMETA|4|10|15|MEDIUM|Authentic Roman Carbonara\nING|black-pepper|Black Pepper|to_taste|coarsely ground|opt=false|anchor=false\nING|egg-yolk|Egg Yolk|4:unit||opt=false|anchor=false\nING|guanciale|Guanciale|150:g|cut into strips|opt=false|anchor=false\nING|pecorino-romano|Pecorino Romano|50:g|finely grated|opt=false|anchor=false\nING|spaghetti|Spaghetti|320:g||opt=false|anchor=true\nSTEP|1|render-guanciale|Crisp guanciale over medium-low heat|480|\nSTEP|2|boil-pasta|Boil spaghetti in salted water|540|100:C\nSTEP|3|emulsify|Toss pasta off heat with rendered fat and egg-pecorino mixture||");
    }

    @Test
    @DisplayName("calculateHash() is independent of authored ingredient order")
    void ingredientOrderIndependenceInHash() {
        RecipeSnapshot orderA = RecipeSnapshot.builder()
                .ingredients(List.of(spaghetti, guanciale, pecorino))
                .steps(List.of(step1))
                .metadata(metadata)
                .build();

        RecipeSnapshot orderB = RecipeSnapshot.builder()
                .ingredients(List.of(guanciale, pecorino, spaghetti))
                .steps(List.of(step1))
                .metadata(metadata)
                .build();

        // Authored order differs
        assertThat(orderA.getIngredients()).containsExactly(spaghetti, guanciale, pecorino);
        assertThat(orderB.getIngredients()).containsExactly(guanciale, pecorino, spaghetti);

        // Canonical strings and hashes are identical
        assertThat(orderA.toCanonicalString()).isEqualTo(orderB.toCanonicalString());
        assertThat(orderA.calculateHash()).isEqualTo(orderB.calculateHash());
    }

    @Test
    @DisplayName("calculateHash() changes with any semantic recipe modification")
    void hashSensitivityToSemanticChanges() {
        RecipeSnapshot baseSnapshot = RecipeSnapshot.builder()
                .ingredients(List.of(spaghetti, guanciale))
                .steps(List.of(step1, step2))
                .metadata(metadata)
                .build();
        String baseHash = baseSnapshot.calculateHash();

        // 1. Changing ingredient quantity (150g -> 120g Guanciale)
        RecipeIngredient modifiedGuanciale =
                guanciale.toBuilder().quantity(Quantity.of(120, Unit.GRAM)).build();
        RecipeSnapshot modifiedIngSnapshot = baseSnapshot.toBuilder()
                .ingredients(List.of(spaghetti, modifiedGuanciale))
                .build();
        assertThat(modifiedIngSnapshot.calculateHash()).isNotEqualTo(baseHash);

        // 2. Changing step temperature (100 C -> 95 C)
        CookingStep modifiedStep2 =
                step2.toBuilder().temperature(Temperature.celsius(95)).build();
        RecipeSnapshot modifiedStepSnapshot =
                baseSnapshot.toBuilder().steps(List.of(step1, modifiedStep2)).build();
        assertThat(modifiedStepSnapshot.calculateHash()).isNotEqualTo(baseHash);

        // 3. Changing metadata servings (4 -> 6)
        CookingMetadata modifiedMetadata = metadata.toBuilder().servings(6).build();
        RecipeSnapshot modifiedMetaSnapshot =
                baseSnapshot.toBuilder().metadata(modifiedMetadata).build();
        assertThat(modifiedMetaSnapshot.calculateHash()).isNotEqualTo(baseHash);
    }

    @Test
    @DisplayName("Collections are unmodifiable defensive copies")
    void collectionsAreUnmodifiable() {
        List<RecipeIngredient> mutableIngredients = new ArrayList<>(List.of(spaghetti, guanciale));
        List<CookingStep> mutableSteps = new ArrayList<>(List.of(step1));

        RecipeSnapshot snapshot = RecipeSnapshot.builder()
                .ingredients(mutableIngredients)
                .steps(mutableSteps)
                .metadata(metadata)
                .build();

        // Modifying original input lists does not affect snapshot
        mutableIngredients.clear();
        mutableSteps.clear();
        assertThat(snapshot.getIngredients()).hasSize(2);
        assertThat(snapshot.getSteps()).hasSize(1);

        // Modifying returned lists directly throws UnsupportedOperationException
        List<RecipeIngredient> snapshotIngredients = snapshot.getIngredients();
        assertThatThrownBy(() -> snapshotIngredients.add(pecorino)).isInstanceOf(UnsupportedOperationException.class);

        List<CookingStep> snapshotSteps = snapshot.getSteps();
        assertThatThrownBy(snapshotSteps::clear).isInstanceOf(UnsupportedOperationException.class);
    }

    @Test
    @DisplayName("Allows recipe snapshot without anchor ingredient")
    void allowsSnapshotWithoutAnchor() {
        RecipeIngredient nonAnchorSpaghetti =
                spaghetti.toBuilder().anchor(false).build();
        RecipeSnapshot snapshot = RecipeSnapshot.builder()
                .ingredients(List.of(nonAnchorSpaghetti, guanciale))
                .steps(List.of(step1))
                .metadata(metadata)
                .build();

        assertThat(snapshot.findAnchorIngredient()).isEmpty();
    }

    @Test
    @DisplayName("Throws exception when metadata is null")
    void throwsWhenMetadataIsNull() {
        assertThatThrownBy(() -> RecipeSnapshot.builder()
                        .ingredients(List.of(spaghetti))
                        .steps(List.of(step1))
                        .metadata(null)
                        .build())
                .isInstanceOf(InvalidRecipeSnapshotException.class)
                .hasMessage("Metadata must not be null");
    }

    @Test
    @DisplayName("Throws exception when ingredients list is null, empty, or contains null")
    void throwsWhenIngredientsInvalid() {
        assertThatThrownBy(() -> RecipeSnapshot.builder()
                        .ingredients(null)
                        .steps(List.of(step1))
                        .metadata(metadata)
                        .build())
                .isInstanceOf(InvalidRecipeSnapshotException.class)
                .hasMessage("Recipe snapshot must contain at least one ingredient");

        assertThatThrownBy(() -> RecipeSnapshot.builder()
                        .ingredients(Collections.emptyList())
                        .steps(List.of(step1))
                        .metadata(metadata)
                        .build())
                .isInstanceOf(InvalidRecipeSnapshotException.class)
                .hasMessage("Recipe snapshot must contain at least one ingredient");

        List<RecipeIngredient> listWithNull = new ArrayList<>();
        listWithNull.add(spaghetti);
        listWithNull.add(null);
        assertThatThrownBy(() -> RecipeSnapshot.builder()
                        .ingredients(listWithNull)
                        .steps(List.of(step1))
                        .metadata(metadata)
                        .build())
                .isInstanceOf(InvalidRecipeSnapshotException.class)
                .hasMessage("Recipe snapshot ingredients must not contain null elements");
    }

    @Test
    @DisplayName("Throws exception when duplicate ingredient slugs are present")
    void throwsOnDuplicateIngredientSlug() {
        RecipeIngredient guancialeUpper = RecipeIngredient.builder()
                .slug(IngredientSlug.of("guanciale"))
                .name("Guanciale")
                .quantity(Quantity.of(150, Unit.GRAM))
                .build();

        RecipeIngredient guancialeCopy = RecipeIngredient.builder()
                .slug(IngredientSlug.of("guanciale"))
                .name("Guanciale stagionato")
                .quantity(Quantity.of(50, Unit.GRAM))
                .build();

        assertThatThrownBy(() -> RecipeSnapshot.builder()
                        .ingredients(List.of(guancialeUpper, guancialeCopy))
                        .steps(List.of(step1))
                        .metadata(metadata)
                        .build())
                .isInstanceOf(InvalidRecipeSnapshotException.class)
                .hasMessage("Duplicate ingredient slug in snapshot: guanciale");
    }

    @Test
    @DisplayName("Throws exception when more than one anchor ingredient is specified")
    void throwsOnMultipleAnchorIngredients() {
        RecipeIngredient anchorSpaghetti = spaghetti; // anchor=true
        RecipeIngredient anchorGuanciale = guanciale.toBuilder().anchor(true).build();

        assertThatThrownBy(() -> RecipeSnapshot.builder()
                        .ingredients(List.of(anchorSpaghetti, anchorGuanciale))
                        .steps(List.of(step1))
                        .metadata(metadata)
                        .build())
                .isInstanceOf(InvalidRecipeSnapshotException.class)
                .hasMessage("Recipe snapshot may have at most one anchor ingredient");
    }

    @Test
    @DisplayName("Throws exception when steps list is null, empty, or contains null")
    void throwsWhenStepsInvalid() {
        assertThatThrownBy(() -> RecipeSnapshot.builder()
                        .ingredients(List.of(spaghetti))
                        .steps(null)
                        .metadata(metadata)
                        .build())
                .isInstanceOf(InvalidRecipeSnapshotException.class)
                .hasMessage("Recipe snapshot must contain at least one cooking step");

        assertThatThrownBy(() -> RecipeSnapshot.builder()
                        .ingredients(List.of(spaghetti))
                        .steps(Collections.emptyList())
                        .metadata(metadata)
                        .build())
                .isInstanceOf(InvalidRecipeSnapshotException.class)
                .hasMessage("Recipe snapshot must contain at least one cooking step");

        List<CookingStep> listWithNull = new ArrayList<>();
        listWithNull.add(step1);
        listWithNull.add(null);
        assertThatThrownBy(() -> RecipeSnapshot.builder()
                        .ingredients(List.of(spaghetti))
                        .steps(listWithNull)
                        .metadata(metadata)
                        .build())
                .isInstanceOf(InvalidRecipeSnapshotException.class)
                .hasMessage("Recipe snapshot steps must not contain null elements");
    }

    @Test
    @DisplayName("Throws exception when duplicate StepId is present across steps")
    void throwsOnDuplicateStepId() {
        CookingStep dupStep = CookingStep.builder()
                .id(StepId.of("render-guanciale"))
                .stepNumber(2)
                .instruction("Repeat render")
                .build();

        assertThatThrownBy(() -> RecipeSnapshot.builder()
                        .ingredients(List.of(spaghetti))
                        .steps(List.of(step1, dupStep))
                        .metadata(metadata)
                        .build())
                .isInstanceOf(InvalidRecipeSnapshotException.class)
                .hasMessage("Duplicate step id in snapshot: render-guanciale");
    }

    @Test
    @DisplayName("Throws exception when step numbers are not contiguous 1..N")
    void throwsOnNonContiguousStepNumbers() {
        // Starts at 2
        CookingStep stepStartingAtTwo = step1.toBuilder().stepNumber(2).build();
        assertThatThrownBy(() -> RecipeSnapshot.builder()
                        .ingredients(List.of(spaghetti))
                        .steps(List.of(stepStartingAtTwo))
                        .metadata(metadata)
                        .build())
                .isInstanceOf(InvalidRecipeSnapshotException.class)
                .hasMessage("Cooking steps must be numbered contiguously starting at 1, expected 1 but got 2");

        // Gap: 1, 3
        CookingStep stepThree = step3; // stepNumber = 3
        assertThatThrownBy(() -> RecipeSnapshot.builder()
                        .ingredients(List.of(spaghetti))
                        .steps(List.of(step1, stepThree))
                        .metadata(metadata)
                        .build())
                .isInstanceOf(InvalidRecipeSnapshotException.class)
                .hasMessage("Cooking steps must be numbered contiguously starting at 1, expected 2 but got 3");

        // Out of order: 2, 1
        CookingStep stepOneAfterTwo = step1; // stepNumber = 1
        CookingStep stepTwoBeforeOne = step2; // stepNumber = 2
        assertThatThrownBy(() -> RecipeSnapshot.builder()
                        .ingredients(List.of(spaghetti))
                        .steps(List.of(stepTwoBeforeOne, stepOneAfterTwo))
                        .metadata(metadata)
                        .build())
                .isInstanceOf(InvalidRecipeSnapshotException.class)
                .hasMessage("Cooking steps must be numbered contiguously starting at 1, expected 1 but got 2");
    }
}
