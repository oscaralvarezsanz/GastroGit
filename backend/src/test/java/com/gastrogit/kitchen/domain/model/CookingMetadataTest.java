package com.gastrogit.kitchen.domain.model;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.gastrogit.kitchen.domain.exception.InvalidRecipeSnapshotException;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;

class CookingMetadataTest {

    @Test
    @DisplayName("Creates valid CookingMetadata with canonical string and total time calculation")
    void createsValidCookingMetadata() {
        CookingMetadata metadata = CookingMetadata.builder()
                .servings(4)
                .prepTimeMinutes(10)
                .cookTimeMinutes(15)
                .difficulty(Difficulty.MEDIUM)
                .notes("Traditional Roman style, no cream")
                .build();

        assertThat(metadata.getServings()).isEqualTo(4);
        assertThat(metadata.getPrepTimeMinutes()).isEqualTo(10);
        assertThat(metadata.getCookTimeMinutes()).isEqualTo(15);
        assertThat(metadata.getTotalTimeMinutes()).isEqualTo(25);
        assertThat(metadata.getDifficulty()).isEqualTo(Difficulty.MEDIUM);
        assertThat(metadata.getNotes()).isEqualTo("Traditional Roman style, no cream");
        assertThat(metadata.toCanonicalString()).isEqualTo("4|10|15|MEDIUM|Traditional Roman style, no cream");
    }

    @Test
    @DisplayName("Normalises whitespace and supports toBuilder")
    void normalisesNotesWhitespaceAndSupportsToBuilder() {
        CookingMetadata metadata = CookingMetadata.builder()
                .servings(2)
                .prepTimeMinutes(5)
                .cookTimeMinutes(10)
                .difficulty(Difficulty.EASY)
                .notes("  Crisp \t guanciale \n thoroughly  ")
                .build();

        assertThat(metadata.getNotes()).isEqualTo("Crisp guanciale thoroughly");
        assertThat(metadata.toCanonicalString()).isEqualTo("2|5|10|EASY|Crisp guanciale thoroughly");

        CookingMetadata updated =
                metadata.toBuilder().servings(6).difficulty(Difficulty.HARD).build();

        assertThat(updated.getServings()).isEqualTo(6);
        assertThat(updated.getDifficulty()).isEqualTo(Difficulty.HARD);
        assertThat(updated.getNotes()).isEqualTo("Crisp guanciale thoroughly");
        assertThat(updated.toCanonicalString()).isEqualTo("6|5|10|HARD|Crisp guanciale thoroughly");
    }

    @ParameterizedTest
    @ValueSource(strings = {"", "   ", "\t\n  "})
    @DisplayName("Blank notes normalize to null and serialize to empty string in canonical representation")
    void blankNotesNormalizeToNull(String blankNotes) {
        CookingMetadata metadata = CookingMetadata.builder()
                .servings(4)
                .prepTimeMinutes(10)
                .cookTimeMinutes(15)
                .difficulty(Difficulty.MEDIUM)
                .notes(blankNotes)
                .build();

        assertThat(metadata.getNotes()).isNull();
        assertThat(metadata.toCanonicalString()).isEqualTo("4|10|15|MEDIUM|");
    }

    @Test
    @DisplayName("Null notes remain null and format as empty string")
    void nullNotesRemainNull() {
        CookingMetadata metadata = CookingMetadata.builder()
                .servings(1)
                .prepTimeMinutes(10)
                .cookTimeMinutes(0)
                .difficulty(Difficulty.EASY)
                .notes(null)
                .build();

        assertThat(metadata.getNotes()).isNull();
        assertThat(metadata.toCanonicalString()).isEqualTo("1|10|0|EASY|");
    }

    @ParameterizedTest
    @ValueSource(ints = {-5, -1, 0, 101, 200})
    @DisplayName("Throws exception on invalid servings")
    void throwsOnInvalidServings(int invalidServings) {
        assertThatThrownBy(() -> CookingMetadata.builder()
                        .servings(invalidServings)
                        .prepTimeMinutes(10)
                        .cookTimeMinutes(15)
                        .difficulty(Difficulty.MEDIUM)
                        .build())
                .isInstanceOf(InvalidRecipeSnapshotException.class)
                .hasMessageContaining("Servings must be between 1 and 100");
    }

    @ParameterizedTest
    @ValueSource(ints = {-1, -10, 10_081, 20_000})
    @DisplayName("Throws exception on invalid prep time")
    void throwsOnInvalidPrepTime(int invalidPrepTime) {
        assertThatThrownBy(() -> CookingMetadata.builder()
                        .servings(4)
                        .prepTimeMinutes(invalidPrepTime)
                        .cookTimeMinutes(15)
                        .difficulty(Difficulty.MEDIUM)
                        .build())
                .isInstanceOf(InvalidRecipeSnapshotException.class)
                .hasMessageContaining("Prep time must be between 0 and 10080 minutes");
    }

    @ParameterizedTest
    @ValueSource(ints = {-1, -10, 10_081, 20_000})
    @DisplayName("Throws exception on invalid cook time")
    void throwsOnInvalidCookTime(int invalidCookTime) {
        assertThatThrownBy(() -> CookingMetadata.builder()
                        .servings(4)
                        .prepTimeMinutes(10)
                        .cookTimeMinutes(invalidCookTime)
                        .difficulty(Difficulty.MEDIUM)
                        .build())
                .isInstanceOf(InvalidRecipeSnapshotException.class)
                .hasMessageContaining("Cook time must be between 0 and 10080 minutes");
    }

    @Test
    @DisplayName("Throws exception when both prep and cook time are zero")
    void throwsWhenTotalTimeIsZero() {
        assertThatThrownBy(() -> CookingMetadata.builder()
                        .servings(4)
                        .prepTimeMinutes(0)
                        .cookTimeMinutes(0)
                        .difficulty(Difficulty.MEDIUM)
                        .build())
                .isInstanceOf(InvalidRecipeSnapshotException.class)
                .hasMessage("Total time (prep + cook) must be greater than 0 minutes");
    }

    @Test
    @DisplayName("Throws exception when difficulty is null")
    void throwsWhenDifficultyIsNull() {
        assertThatThrownBy(() -> CookingMetadata.builder()
                        .servings(4)
                        .prepTimeMinutes(10)
                        .cookTimeMinutes(15)
                        .difficulty(null)
                        .build())
                .isInstanceOf(InvalidRecipeSnapshotException.class)
                .hasMessage("Difficulty must not be null");
    }

    @Test
    @DisplayName("Throws exception when notes contain pipe character")
    void throwsWhenNotesContainPipe() {
        assertThatThrownBy(() -> CookingMetadata.builder()
                        .servings(4)
                        .prepTimeMinutes(10)
                        .cookTimeMinutes(15)
                        .difficulty(Difficulty.MEDIUM)
                        .notes("Forbidden | separator")
                        .build())
                .isInstanceOf(InvalidRecipeSnapshotException.class)
                .hasMessage("Metadata notes must not contain '|'");
    }

    @Test
    @DisplayName("Throws exception when notes exceed 1000 characters")
    void throwsWhenNotesExceedMaxLength() {
        String longNotes = "a".repeat(1001);
        assertThatThrownBy(() -> CookingMetadata.builder()
                        .servings(4)
                        .prepTimeMinutes(10)
                        .cookTimeMinutes(15)
                        .difficulty(Difficulty.MEDIUM)
                        .notes(longNotes)
                        .build())
                .isInstanceOf(InvalidRecipeSnapshotException.class)
                .hasMessage("Metadata notes must not exceed 1000 characters");
    }
}
