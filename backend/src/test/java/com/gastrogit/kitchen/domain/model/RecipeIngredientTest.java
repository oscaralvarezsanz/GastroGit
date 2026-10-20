package com.gastrogit.kitchen.domain.model;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.gastrogit.kitchen.domain.exception.InvalidIngredientException;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.NullAndEmptySource;
import org.junit.jupiter.params.provider.ValueSource;

class RecipeIngredientTest {

    @Test
    @DisplayName("Valid Carbonara ingredients match canonical strings and autoderive slugs")
    void validCarbonaraIngredients() {
        RecipeIngredient spaghetti = RecipeIngredient.builder()
                .name("Spaghetti")
                .quantity(Quantity.of(320, Unit.GRAM))
                .anchor(true)
                .build();

        assertThat(spaghetti.getSlug().getValue()).isEqualTo("spaghetti");
        assertThat(spaghetti.getName()).isEqualTo("Spaghetti");
        assertThat(spaghetti.getQuantity()).isEqualTo(Quantity.of(320, Unit.GRAM));
        assertThat(spaghetti.getPreparation()).isNull();
        assertThat(spaghetti.isOptional()).isFalse();
        assertThat(spaghetti.isAnchor()).isTrue();
        assertThat(spaghetti.toCanonicalString()).isEqualTo("spaghetti|Spaghetti|320:g||opt=false|anchor=true");

        RecipeIngredient guanciale = RecipeIngredient.builder()
                .name("Guanciale")
                .quantity(Quantity.of(150, Unit.GRAM))
                .preparation("cut into 5mm strips")
                .build();

        assertThat(guanciale.getSlug().getValue()).isEqualTo("guanciale");
        assertThat(guanciale.getName()).isEqualTo("Guanciale");
        assertThat(guanciale.getPreparation()).isEqualTo("cut into 5mm strips");
        assertThat(guanciale.isOptional()).isFalse();
        assertThat(guanciale.isAnchor()).isFalse();
        assertThat(guanciale.toCanonicalString())
                .isEqualTo("guanciale|Guanciale|150:g|cut into 5mm strips|opt=false|anchor=false");

        RecipeIngredient pepper = RecipeIngredient.builder()
                .name("Black Pepper")
                .quantity(Quantity.toTaste())
                .build();

        assertThat(pepper.getSlug().getValue()).isEqualTo("black-pepper");
        assertThat(pepper.getName()).isEqualTo("Black Pepper");
        assertThat(pepper.getPreparation()).isNull();
        assertThat(pepper.isOptional()).isFalse();
        assertThat(pepper.isAnchor()).isFalse();
        assertThat(pepper.toCanonicalString()).isEqualTo("black-pepper|Black Pepper|to_taste||opt=false|anchor=false");
    }

    @Test
    @DisplayName("Whitespace and preparation normalisation")
    void whitespaceAndPreparationNormalisation() {
        RecipeIngredient ingredient = RecipeIngredient.builder()
                .name("  Pecorino   Romano  ")
                .quantity(Quantity.of(50, Unit.GRAM))
                .preparation("  freshly   grated ")
                .build();

        assertThat(ingredient.getName()).isEqualTo("Pecorino Romano");
        assertThat(ingredient.getSlug().getValue()).isEqualTo("pecorino-romano");
        assertThat(ingredient.getPreparation()).isEqualTo("freshly grated");

        RecipeIngredient emptyPrep = ingredient.toBuilder().preparation("").build();
        assertThat(emptyPrep.getPreparation()).isNull();

        RecipeIngredient blankPrep =
                ingredient.toBuilder().preparation("   \t\n ").build();
        assertThat(blankPrep.getPreparation()).isNull();

        RecipeIngredient nullPrep = ingredient.toBuilder().preparation(null).build();
        assertThat(nullPrep.getPreparation()).isNull();
    }

    @Test
    @DisplayName("Explicit slug override and toBuilder behavior")
    void explicitSlugOverrideAndToBuilder() {
        IngredientSlug customSlug = IngredientSlug.of("guanciale-amatrice");
        RecipeIngredient ingredient = RecipeIngredient.builder()
                .slug(customSlug)
                .name("Guanciale")
                .quantity(Quantity.of(150, Unit.GRAM))
                .build();

        assertThat(ingredient.getSlug()).isEqualTo(customSlug);
        assertThat(ingredient.getSlug().getValue()).isEqualTo("guanciale-amatrice");

        RecipeIngredient modified =
                ingredient.toBuilder().preparation("diced").optional(true).build();

        assertThat(modified.getSlug()).isEqualTo(customSlug);
        assertThat(modified.getName()).isEqualTo("Guanciale");
        assertThat(modified.getPreparation()).isEqualTo("diced");
        assertThat(modified.isOptional()).isTrue();
        assertThat(modified.isAnchor()).isFalse();
    }

    @Test
    @DisplayName("Anchor ingredient must have a measured quantity")
    void anchorMustHaveMeasuredQuantity() {
        assertThatThrownBy(() -> RecipeIngredient.builder()
                        .name("Black Pepper")
                        .quantity(Quantity.toTaste())
                        .anchor(true)
                        .build())
                .isInstanceOf(InvalidIngredientException.class)
                .hasMessage("Anchor ingredient must have a measured quantity");
    }

    @Test
    @DisplayName("Anchor ingredient cannot be optional")
    void anchorCannotBeOptional() {
        assertThatThrownBy(() -> RecipeIngredient.builder()
                        .name("Spaghetti")
                        .quantity(Quantity.of(320, Unit.GRAM))
                        .anchor(true)
                        .optional(true)
                        .build())
                .isInstanceOf(InvalidIngredientException.class)
                .hasMessage("Anchor ingredient cannot be optional");

        RecipeIngredient validAnchor = RecipeIngredient.builder()
                .name("Spaghetti")
                .quantity(Quantity.of(320, Unit.GRAM))
                .anchor(true)
                .build();

        assertThatThrownBy(() -> validAnchor.toBuilder().optional(true).build())
                .isInstanceOf(InvalidIngredientException.class)
                .hasMessage("Anchor ingredient cannot be optional");
    }

    @ParameterizedTest
    @NullAndEmptySource
    @ValueSource(strings = {"   ", "\t\r\n"})
    @DisplayName("Rejects null or blank name")
    void rejectsNullOrBlankName(String invalidName) {
        assertThatThrownBy(() -> RecipeIngredient.builder()
                        .name(invalidName)
                        .quantity(Quantity.of(100, Unit.GRAM))
                        .build())
                .isInstanceOf(InvalidIngredientException.class)
                .hasMessage("Ingredient name must not be null or blank");
    }

    @Test
    @DisplayName("Rejects name containing delimiter pipe")
    void rejectsNameContainingPipe() {
        assertThatThrownBy(() -> RecipeIngredient.builder()
                        .name("Pecorino|Romano")
                        .quantity(Quantity.of(50, Unit.GRAM))
                        .build())
                .isInstanceOf(InvalidIngredientException.class)
                .hasMessage("Ingredient name must not contain '|'");
    }

    @Test
    @DisplayName("Rejects name exceeding max length (100 chars)")
    void rejectsNameExceedingMaxLength() {
        String longName = "a".repeat(101);
        assertThatThrownBy(() -> RecipeIngredient.builder()
                        .name(longName)
                        .quantity(Quantity.of(100, Unit.GRAM))
                        .build())
                .isInstanceOf(InvalidIngredientException.class)
                .hasMessage("Ingredient name must not exceed 100 characters");

        String boundary100 = "a".repeat(100);
        RecipeIngredient ok = RecipeIngredient.builder()
                .name(boundary100)
                .quantity(Quantity.of(100, Unit.GRAM))
                .build();
        assertThat(ok.getName()).hasSize(100);
    }

    @ParameterizedTest
    @ValueSource(strings = {"???", "---!!---", "!@#$%"})
    @DisplayName("Rejects name with no alphanumeric characters even with explicit slug")
    void rejectsNameWithNoAlphanumericCharacters(String invalidName) {
        assertThatThrownBy(() -> RecipeIngredient.builder()
                        .name(invalidName)
                        .quantity(Quantity.of(100, Unit.GRAM))
                        .build())
                .isInstanceOf(InvalidIngredientException.class)
                .hasMessage("Ingredient slug must contain at least one alphanumeric character");

        assertThatThrownBy(() -> RecipeIngredient.builder()
                        .slug(IngredientSlug.of("custom-slug"))
                        .name(invalidName)
                        .quantity(Quantity.of(100, Unit.GRAM))
                        .build())
                .isInstanceOf(InvalidIngredientException.class)
                .hasMessage("Ingredient slug must contain at least one alphanumeric character");
    }

    @Test
    @DisplayName("Rejects null quantity")
    void rejectsNullQuantity() {
        assertThatThrownBy(() -> RecipeIngredient.builder()
                        .name("Spaghetti")
                        .quantity(null)
                        .build())
                .isInstanceOf(InvalidIngredientException.class)
                .hasMessage("Ingredient quantity must not be null");
    }

    @Test
    @DisplayName("Rejects preparation containing delimiter pipe")
    void rejectsPreparationContainingPipe() {
        assertThatThrownBy(() -> RecipeIngredient.builder()
                        .name("Pecorino Romano")
                        .quantity(Quantity.of(50, Unit.GRAM))
                        .preparation("freshly|grated")
                        .build())
                .isInstanceOf(InvalidIngredientException.class)
                .hasMessage("Ingredient preparation must not contain '|'");
    }

    @Test
    @DisplayName("Rejects preparation exceeding max length (200 chars)")
    void rejectsPreparationExceedingMaxLength() {
        String longPrep = "a".repeat(201);
        assertThatThrownBy(() -> RecipeIngredient.builder()
                        .name("Pecorino Romano")
                        .quantity(Quantity.of(50, Unit.GRAM))
                        .preparation(longPrep)
                        .build())
                .isInstanceOf(InvalidIngredientException.class)
                .hasMessage("Ingredient preparation must not exceed 200 characters");

        String boundary200 = "a".repeat(200);
        RecipeIngredient ok = RecipeIngredient.builder()
                .name("Pecorino Romano")
                .quantity(Quantity.of(50, Unit.GRAM))
                .preparation(boundary200)
                .build();
        assertThat(ok.getPreparation()).hasSize(200);
    }

    @Test
    @DisplayName("Value equality and hashCode")
    void valueEqualityAndHashCode() {
        RecipeIngredient i1 = RecipeIngredient.builder()
                .name("Pecorino Romano")
                .quantity(Quantity.of(50, Unit.GRAM))
                .preparation("freshly grated")
                .build();

        RecipeIngredient i2 = RecipeIngredient.builder()
                .name("  Pecorino   Romano ")
                .quantity(Quantity.of(50, Unit.GRAM))
                .preparation("  freshly grated  ")
                .build();

        assertThat(i1).isEqualTo(i2);
        assertThat(i1.hashCode()).isEqualTo(i2.hashCode());
    }
}
