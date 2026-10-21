package com.gastrogit.versioning.domain.model;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.gastrogit.versioning.domain.exception.InvalidRecipeException;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.NullAndEmptySource;
import org.junit.jupiter.params.provider.ValueSource;

class RecipeSlugTest {

    @Test
    @DisplayName("Normalises standard recipe names")
    void normalisesStandardRecipeNames() {
        assertThat(RecipeSlug.fromName("Carbonara Clásica").getValue()).isEqualTo("carbonara-clasica");
        assertThat(RecipeSlug.fromName("Boeuf Bourguignon (Grand-Mère)").getValue())
                .isEqualTo("boeuf-bourguignon-grand-mere");
    }

    @Test
    @DisplayName("Strips diacritics and special characters")
    void stripsDiacriticsAndSpecialCharacters() {
        assertThat(RecipeSlug.fromName("Crème Brûlée #1").getValue()).isEqualTo("creme-brulee-1");
        assertThat(RecipeSlug.fromName("Paella Valenciana!").getValue()).isEqualTo("paella-valenciana");
    }

    @Test
    @DisplayName("Replaces special Latin ligatures and characters")
    void replacesSpecialLatinLigatures() {
        assertThat(RecipeSlug.fromName("Kiełbasa").getValue()).isEqualTo("kielbasa");
        assertThat(RecipeSlug.fromName("Bœuf Bourguignon").getValue()).isEqualTo("boeuf-bourguignon");
        assertThat(RecipeSlug.fromName("Rød grød").getValue()).isEqualTo("rod-grod");
        assertThat(RecipeSlug.fromName("Æbleskiver").getValue()).isEqualTo("aebleskiver");
        assertThat(RecipeSlug.fromName("WEIßBIER").getValue()).isEqualTo("weissbier");
        assertThat(RecipeSlug.fromName("Weißwurst").getValue()).isEqualTo("weisswurst");
    }

    @Test
    @DisplayName("Collapses multiple spaces and punctuation, trims hyphens")
    void collapsesMultipleSpacesAndPunctuation() {
        assertThat(RecipeSlug.fromName("  -- Pasta   e    Fagioli!! -- ").getValue())
                .isEqualTo("pasta-e-fagioli");
    }

    @Test
    @DisplayName("Equality between fromName and of")
    void equalityBetweenFromNameAndOf() {
        RecipeSlug fromName = RecipeSlug.fromName("Carbonara Clásica");
        RecipeSlug ofSlug = RecipeSlug.of("carbonara-clasica");

        assertThat(fromName).isEqualTo(ofSlug);
        assertThat(fromName.hashCode()).isEqualTo(ofSlug.hashCode());
        assertThat(fromName.getValue()).isEqualTo("carbonara-clasica");
    }

    @ParameterizedTest
    @NullAndEmptySource
    @ValueSource(strings = {"   ", "\t\n"})
    @DisplayName("Rejects null or blank input")
    void rejectsNullOrBlankInput(String input) {
        assertThatThrownBy(() -> RecipeSlug.of(input))
                .isInstanceOf(InvalidRecipeException.class)
                .hasMessage("Recipe slug must not be null or blank");
    }

    @ParameterizedTest
    @ValueSource(strings = {"---!!---", "???", "---", "!@#$%^&*()", "!!!"})
    @DisplayName("Rejects input with no alphanumeric characters")
    void rejectsNoAlphanumericCharacters(String input) {
        assertThatThrownBy(() -> RecipeSlug.fromName(input))
                .isInstanceOf(InvalidRecipeException.class)
                .hasMessage("Recipe slug must contain at least one alphanumeric character");
    }

    @Test
    @DisplayName("Rejects slug exceeding max length (100 chars)")
    void rejectsExceedingMaxLength() {
        String longInput = "a".repeat(101);
        assertThatThrownBy(() -> RecipeSlug.of(longInput))
                .isInstanceOf(InvalidRecipeException.class)
                .hasMessage("Recipe slug must not exceed 100 characters");

        String boundary100 = "a".repeat(100);
        assertThat(RecipeSlug.of(boundary100).getValue()).hasSize(100);
    }

    @Test
    @DisplayName("Supports builder and toBuilder")
    void supportsBuilderAndToBuilder() {
        RecipeSlug slug = RecipeSlug.builder().value("Carbonara").build();
        assertThat(slug.getValue()).isEqualTo("carbonara");

        RecipeSlug modified = slug.toBuilder().value("Pasta Fresca").build();
        assertThat(modified.getValue()).isEqualTo("pasta-fresca");
    }
}
