package com.gastrogit.kitchen.domain.model;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.gastrogit.kitchen.domain.exception.InvalidCookingStepException;
import java.util.UUID;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.NullAndEmptySource;
import org.junit.jupiter.params.provider.ValueSource;

class CookingStepTest {

    @Test
    @DisplayName("Creates valid Carbonara cooking steps and formats canonical strings")
    void createsCarbonaraStepsWithCanonicalStrings() {
        CookingStep step1 = CookingStep.builder()
                .id(StepId.of("render-guanciale"))
                .stepNumber(1)
                .instruction("Crisp guanciale over medium-low heat")
                .durationSeconds(480)
                .temperature(null)
                .build();

        CookingStep step2 = CookingStep.builder()
                .id(StepId.of("boil-pasta"))
                .stepNumber(2)
                .instruction("Boil spaghetti in salted water")
                .durationSeconds(540)
                .temperature(Temperature.celsius(100))
                .build();

        CookingStep step3 = CookingStep.builder()
                .id(StepId.of("emulsify"))
                .stepNumber(3)
                .instruction("Toss off heat with egg-pecorino paste")
                .durationSeconds(null)
                .temperature(null)
                .build();

        assertThat(step1.toCanonicalString()).isEqualTo("1|render-guanciale|Crisp guanciale over medium-low heat|480|");
        assertThat(step2.toCanonicalString()).isEqualTo("2|boil-pasta|Boil spaghetti in salted water|540|100:C");
        assertThat(step3.toCanonicalString()).isEqualTo("3|emulsify|Toss off heat with egg-pecorino paste||");
    }

    @Test
    @DisplayName("Normalises instruction whitespace and supports toBuilder")
    void normalisesWhitespaceAndSupportsToBuilder() {
        CookingStep step = CookingStep.builder()
                .id(StepId.of("render-guanciale"))
                .stepNumber(1)
                .instruction("  Crisp   the   guanciale  ")
                .durationSeconds(300)
                .build();

        assertThat(step.getInstruction()).isEqualTo("Crisp the guanciale");

        CookingStep modified = step.toBuilder().stepNumber(4).build();
        assertThat(modified.getStepNumber()).isEqualTo(4);
        assertThat(modified.getId()).isEqualTo(step.getId());
        assertThat(modified.getInstruction()).isEqualTo(step.getInstruction());
        assertThat(modified.getDurationSeconds()).isEqualTo(300);
    }

    @Test
    @DisplayName("Rejects null id")
    void rejectsNullId() {
        assertThatThrownBy(() -> CookingStep.builder()
                        .id(null)
                        .stepNumber(1)
                        .instruction("Cook")
                        .build())
                .isInstanceOf(InvalidCookingStepException.class)
                .hasMessage("Cooking step id must not be null");
    }

    @ParameterizedTest
    @ValueSource(ints = {0, -1, -100})
    @DisplayName("Rejects stepNumber < 1")
    void rejectsInvalidStepNumber(int stepNumber) {
        assertThatThrownBy(() -> CookingStep.builder()
                        .id(StepId.of("step-1"))
                        .stepNumber(stepNumber)
                        .instruction("Cook")
                        .build())
                .isInstanceOf(InvalidCookingStepException.class)
                .hasMessage("Step number must be >= 1, got: " + stepNumber);
    }

    @ParameterizedTest
    @NullAndEmptySource
    @ValueSource(strings = {"   ", "\t\n"})
    @DisplayName("Rejects null or blank instruction")
    void rejectsNullOrBlankInstruction(String instruction) {
        assertThatThrownBy(() -> CookingStep.builder()
                        .id(StepId.of("step-1"))
                        .stepNumber(1)
                        .instruction(instruction)
                        .build())
                .isInstanceOf(InvalidCookingStepException.class)
                .hasMessage("Cooking step instruction must not be null or blank");
    }

    @Test
    @DisplayName("Rejects instruction containing pipe delimiter")
    void rejectsInstructionContainingPipe() {
        assertThatThrownBy(() -> CookingStep.builder()
                        .id(StepId.of("step-1"))
                        .stepNumber(1)
                        .instruction("Cook | stir")
                        .build())
                .isInstanceOf(InvalidCookingStepException.class)
                .hasMessage("Cooking step instruction must not contain '|'");
    }

    @Test
    @DisplayName("Rejects instruction exceeding max length (2000 chars)")
    void rejectsInstructionExceedingMaxLength() {
        String longInstruction = "a".repeat(2001);
        assertThatThrownBy(() -> CookingStep.builder()
                        .id(StepId.of("step-1"))
                        .stepNumber(1)
                        .instruction(longInstruction)
                        .build())
                .isInstanceOf(InvalidCookingStepException.class)
                .hasMessage("Cooking step instruction must not exceed 2000 characters");

        String boundary2000 = "a".repeat(2000);
        CookingStep step = CookingStep.builder()
                .id(StepId.of("step-1"))
                .stepNumber(1)
                .instruction(boundary2000)
                .build();
        assertThat(step.getInstruction()).hasSize(2000);
    }

    @ParameterizedTest
    @ValueSource(ints = {0, -1, -10, 604_801, 1_000_000})
    @DisplayName("Rejects durationSeconds outside [1, 604800]")
    void rejectsInvalidDurationSeconds(int durationSeconds) {
        assertThatThrownBy(() -> CookingStep.builder()
                        .id(StepId.of("step-1"))
                        .stepNumber(1)
                        .instruction("Cook")
                        .durationSeconds(durationSeconds)
                        .build())
                .isInstanceOf(InvalidCookingStepException.class)
                .hasMessage("Step duration must be between 1 and 604800 seconds, got: " + durationSeconds);
    }

    @Test
    @DisplayName("Accepts valid boundary durations 1 and 604800 seconds")
    void acceptsBoundaryDurations() {
        CookingStep minStep = CookingStep.builder()
                .id(StepId.of("step-1"))
                .stepNumber(1)
                .instruction("Flash sear")
                .durationSeconds(1)
                .build();
        assertThat(minStep.getDurationSeconds()).isEqualTo(1);

        CookingStep maxStep = CookingStep.builder()
                .id(StepId.of("step-2"))
                .stepNumber(2)
                .instruction("Dry age / ferment")
                .durationSeconds(604_800)
                .build();
        assertThat(maxStep.getDurationSeconds()).isEqualTo(604_800);
    }

    @Test
    void shouldProduceIdenticalV1CanonicalStringWhenPhotoIsNull() {
        CookingStep stepWithFiveArgConstructor =
                new CookingStep(StepId.of("render-guanciale"), 1, "Crisp guanciale over medium-low heat", 480, null);
        CookingStep stepWithNullPhoto = CookingStep.builder()
                .id(StepId.of("render-guanciale"))
                .stepNumber(1)
                .instruction("Crisp guanciale over medium-low heat")
                .durationSeconds(480)
                .temperature(null)
                .photo(null)
                .build();

        assertThat(stepWithFiveArgConstructor.toCanonicalString())
                .isEqualTo("1|render-guanciale|Crisp guanciale over medium-low heat|480|");
        assertThat(stepWithNullPhoto.toCanonicalString()).isEqualTo(stepWithFiveArgConstructor.toCanonicalString());
    }

    @Test
    void shouldAppendPhotoToCanonicalStringWhenPhotoIsPresent() {
        UUID mediaId = UUID.randomUUID();
        String sha256 = "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef";
        MediaRef photo = MediaRef.builder()
                .mediaId(mediaId)
                .sha256(sha256)
                .width(800)
                .height(600)
                .altText("Crisp guanciale")
                .build();

        CookingStep step = CookingStep.builder()
                .id(StepId.of("render-guanciale"))
                .stepNumber(1)
                .instruction("Crisp guanciale over medium-low heat")
                .durationSeconds(480)
                .photo(photo)
                .build();

        assertThat(step.toCanonicalString())
                .isEqualTo("1|render-guanciale|Crisp guanciale over medium-low heat|480||PHOTO:"
                        + mediaId
                        + "|"
                        + sha256
                        + "|Crisp guanciale");
    }
}
