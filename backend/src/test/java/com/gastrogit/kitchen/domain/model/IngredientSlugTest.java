package com.gastrogit.kitchen.domain.model;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.gastrogit.kitchen.domain.exception.InvalidIngredientException;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.NullAndEmptySource;
import org.junit.jupiter.params.provider.ValueSource;

class IngredientSlugTest {

    @Test
    @DisplayName("Normalises standard ingredient names")
    void normalisesStandardNames() {
        assertThat(IngredientSlug.fromName("Guanciale").getValue()).isEqualTo("guanciale");
        assertThat(IngredientSlug.fromName("Pecorino Romano").getValue()).isEqualTo("pecorino-romano");
        assertThat(IngredientSlug.fromName("Harina 00").getValue()).isEqualTo("harina-00");
    }

    @Test
    @DisplayName("Strips diacritics and special characters")
    void stripsDiacriticsAndSpecialCharacters() {
        assertThat(IngredientSlug.fromName("Jalapeño Ibérico (100%)").getValue())
                .isEqualTo("jalapeno-iberico-100");
        assertThat(IngredientSlug.fromName("Crème fraîche").getValue()).isEqualTo("creme-fraiche");
        assertThat(IngredientSlug.fromName("Weißbier").getValue()).isEqualTo("weissbier");
    }

    @Test
    @DisplayName("Replaces special Latin ligatures not decomposed by NFD")
    void replacesSpecialLatinLigatures() {
        assertThat(IngredientSlug.fromName("Kiełbasa").getValue()).isEqualTo("kielbasa");
        assertThat(IngredientSlug.fromName("Bœuf Bourguignon").getValue()).isEqualTo("boeuf-bourguignon");
        assertThat(IngredientSlug.fromName("Rød grød").getValue()).isEqualTo("rod-grod");
        assertThat(IngredientSlug.fromName("Æbleskiver").getValue()).isEqualTo("aebleskiver");
        assertThat(IngredientSlug.fromName("WEIßBIER").getValue()).isEqualTo("weissbier");
    }

    @Test
    @DisplayName("Collapses multiple spaces/punctuation and trims leading/trailing hyphens")
    void collapsesMultipleSpacesAndPunctuation() {
        assertThat(IngredientSlug.fromName("  -- Extra-Virgin   Olive Oil!! -- ")
                        .getValue())
                .isEqualTo("extra-virgin-olive-oil");
    }

    @Test
    @DisplayName("Equality between fromName and of")
    void equalityBetweenFromNameAndOf() {
        IngredientSlug fromName = IngredientSlug.fromName("Pecorino Romano");
        IngredientSlug ofSlug = IngredientSlug.of("pecorino-romano");

        assertThat(fromName).isEqualTo(ofSlug);
        assertThat(fromName.hashCode()).isEqualTo(ofSlug.hashCode());
        assertThat(fromName.getValue()).isEqualTo("pecorino-romano");
    }

    @ParameterizedTest
    @NullAndEmptySource
    @ValueSource(strings = {"   ", "\t\n"})
    @DisplayName("Rejects null or blank input")
    void rejectsNullOrBlankInput(String input) {
        assertThatThrownBy(() -> IngredientSlug.of(input))
                .isInstanceOf(InvalidIngredientException.class)
                .hasMessage("Ingredient slug input must not be null or blank");
    }

    @ParameterizedTest
    @ValueSource(strings = {"---!!---", "???", "---", "!@#$%^&*()"})
    @DisplayName("Rejects input with no alphanumeric characters")
    void rejectsNoAlphanumericCharacters(String input) {
        assertThatThrownBy(() -> IngredientSlug.fromName(input))
                .isInstanceOf(InvalidIngredientException.class)
                .hasMessage("Ingredient slug must contain at least one alphanumeric character");
    }

    @Test
    @DisplayName("Rejects slug exceeding max length (100 chars)")
    void rejectsExceedingMaxLength() {
        String longInput = "a".repeat(101);
        assertThatThrownBy(() -> IngredientSlug.of(longInput))
                .isInstanceOf(InvalidIngredientException.class)
                .hasMessage("Ingredient slug must not exceed 100 characters");

        String boundary100 = "a".repeat(100);
        assertThat(IngredientSlug.of(boundary100).getValue()).hasSize(100);
    }

    @Test
    @DisplayName("Supports builder and toBuilder")
    void supportsBuilderAndToBuilder() {
        IngredientSlug slug = IngredientSlug.builder().value("Guanciale").build();
        assertThat(slug.getValue()).isEqualTo("guanciale");

        IngredientSlug modified = slug.toBuilder().value("Pecorino Romano").build();
        assertThat(modified.getValue()).isEqualTo("pecorino-romano");
    }
}
