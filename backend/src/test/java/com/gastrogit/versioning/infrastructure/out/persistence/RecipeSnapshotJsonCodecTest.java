package com.gastrogit.versioning.infrastructure.out.persistence;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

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
import com.gastrogit.versioning.domain.model.CommitHash;
import com.gastrogit.versioning.infrastructure.out.persistence.json.RecipeSnapshotJsonCodec;
import java.util.List;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import tools.jackson.databind.ObjectMapper;

class RecipeSnapshotJsonCodecTest {

    private RecipeSnapshotJsonCodec codec;

    @BeforeEach
    void setUp() {
        codec = new RecipeSnapshotJsonCodec();
    }

    @Test
    @DisplayName("Constructor with custom ObjectMapper initializes properly")
    void constructorWithCustomMapper() {
        RecipeSnapshotJsonCodec customCodec = new RecipeSnapshotJsonCodec(new ObjectMapper());
        assertThat(customCodec).isNotNull();
    }

    @Test
    @DisplayName("Round-trips Carbonara snapshot preserving equality and hash integrity")
    void roundTripsCarbonaraSnapshotPreservingEqualityAndHashIntegrity() {
        RecipeIngredient spaghetti = RecipeIngredient.builder()
                .slug(IngredientSlug.of("spaghetti"))
                .name("Spaghetti")
                .quantity(Quantity.of("320", Unit.GRAM))
                .anchor(true)
                .build();

        RecipeIngredient guanciale = RecipeIngredient.builder()
                .slug(IngredientSlug.of("guanciale"))
                .name("Guanciale")
                .quantity(Quantity.of("150", Unit.GRAM))
                .preparation("cut into thick strips")
                .build();

        RecipeIngredient pecorino = RecipeIngredient.builder()
                .slug(IngredientSlug.of("pecorino-romano"))
                .name("Pecorino Romano")
                .quantity(Quantity.of("50", Unit.GRAM))
                .preparation("finely grated")
                .build();

        RecipeIngredient pepper = RecipeIngredient.builder()
                .slug(IngredientSlug.of("black-pepper"))
                .name("Black Pepper")
                .quantity(Quantity.toTaste())
                .preparation("freshly cracked")
                .build();

        RecipeIngredient parsley = RecipeIngredient.builder()
                .slug(IngredientSlug.of("fresh-parsley"))
                .name("Fresh Parsley")
                .quantity(Quantity.toTaste())
                .preparation("chopped")
                .optional(true)
                .build();

        CookingStep step1 = CookingStep.builder()
                .id(StepId.of("crisp-guanciale"))
                .stepNumber(1)
                .instruction("Crisp guanciale strips in a skillet over medium-low heat until browned and fat renders")
                .durationSeconds(480)
                .temperature(Temperature.celsius(160))
                .build();

        CookingStep step2 = CookingStep.builder()
                .id(StepId.of("whisk-sabayon"))
                .stepNumber(2)
                .instruction("Whisk egg yolks, grated Pecorino Romano and black pepper in a bowl into a paste")
                .durationSeconds(120)
                .build();

        CookingStep step3 = CookingStep.builder()
                .id(StepId.of("boil-and-emulsify"))
                .stepNumber(3)
                .instruction(
                        "Boil spaghetti al dente, transfer to skillet, then off-heat toss with egg mixture and pasta water")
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

        RecipeSnapshot original = RecipeSnapshot.builder()
                .ingredients(List.of(spaghetti, guanciale, pecorino, pepper, parsley))
                .steps(List.of(step1, step2, step3))
                .metadata(metadata)
                .build();

        String json = codec.toJson(original);
        assertThat(json).isNotBlank();
        assertThat(json).contains("\"ingredients\"").contains("\"steps\"").contains("\"metadata\"");

        RecipeSnapshot reloaded = codec.fromJson(json);

        assertThat(reloaded).isEqualTo(original);
        assertThat(reloaded.calculateHash()).isEqualTo(original.calculateHash());

        CommitHash originalHash = CommitHash.calculate(original, null, null);
        CommitHash reloadedHash = CommitHash.calculate(reloaded, null, null);
        assertThat(reloadedHash).isEqualTo(originalHash);
    }

    @Test
    @DisplayName("Round-trips snapshot with Fahrenheit, decimal amounts and nullable fields")
    void roundTripsSnapshotWithFahrenheitAndNullables() {
        RecipeIngredient milk = RecipeIngredient.builder()
                .slug(IngredientSlug.of("whole-milk"))
                .name("Whole Milk")
                .quantity(Quantity.of("1.5", Unit.LITER))
                .build();

        CookingStep bake = CookingStep.builder()
                .id(StepId.of("bake-dish"))
                .stepNumber(1)
                .instruction("Bake in preheated oven")
                .temperature(Temperature.fahrenheit(350))
                .build();

        CookingMetadata meta = CookingMetadata.builder()
                .servings(8)
                .prepTimeMinutes(20)
                .cookTimeMinutes(40)
                .difficulty(Difficulty.HARD)
                .build();

        RecipeSnapshot snapshot = RecipeSnapshot.builder()
                .ingredients(List.of(milk))
                .steps(List.of(bake))
                .metadata(meta)
                .build();

        String json = codec.toJson(snapshot);
        RecipeSnapshot reloaded = codec.fromJson(json);

        assertThat(reloaded).isEqualTo(snapshot);
        assertThat(reloaded.calculateHash()).isEqualTo(snapshot.calculateHash());
    }

    @Test
    @DisplayName("Throws IllegalArgumentException when serialising null snapshot")
    void rejectsNullSnapshotOnSerialisation() {
        assertThatThrownBy(() -> codec.toJson(null)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    @DisplayName("Throws IllegalArgumentException when deserialising invalid or empty JSON")
    void rejectsInvalidOrEmptyJsonOnDeserialisation() {
        assertThatThrownBy(() -> codec.fromJson(null)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> codec.fromJson("   ")).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> codec.fromJson("{ not valid json }")).isInstanceOf(IllegalArgumentException.class);
    }
}
