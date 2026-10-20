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

class StepIdTest {

    @Test
    @DisplayName("Accepts valid tokens including single-char and kebab-case strings")
    void acceptsValidTokens() {
        assertThat(StepId.of("step-1").getValue()).isEqualTo("step-1");
        assertThat(StepId.of("render-guanciale").getValue()).isEqualTo("render-guanciale");
        assertThat(StepId.of("a").getValue()).isEqualTo("a");
        assertThat(StepId.of("123").getValue()).isEqualTo("123");
    }

    @Test
    @DisplayName("Accepts generated UUID step identifiers")
    void acceptsGeneratedUuid() {
        StepId generated = StepId.generate();
        assertThat(generated.getValue()).isNotBlank();
        assertThat(UUID.fromString(generated.getValue())).isNotNull();
    }

    @Test
    @DisplayName("Normalises uppercase and surrounding whitespace")
    void normalisesUppercaseAndSurroundingWhitespace() {
        StepId stepId = StepId.of("  Render-Guanciale  ");
        assertThat(stepId.getValue()).isEqualTo("render-guanciale");
    }

    @ParameterizedTest
    @NullAndEmptySource
    @ValueSource(strings = {"   ", "\t\n"})
    @DisplayName("Rejects null or blank values")
    void rejectsNullOrBlank(String value) {
        assertThatThrownBy(() -> StepId.of(value))
                .isInstanceOf(InvalidCookingStepException.class)
                .hasMessage("StepId must not be null or blank");
    }

    @ParameterizedTest
    @ValueSource(strings = {"-step", "step-", "step--1", "step_1", "step|1", "step.1", "step 1", "step/1"})
    @DisplayName("Rejects leading/trailing hyphens, consecutive hyphens, and non-alphanumeric chars")
    void rejectsInvalidCharactersAndHyphenUsage(String value) {
        assertThatThrownBy(() -> StepId.of(value))
                .isInstanceOf(InvalidCookingStepException.class)
                .hasMessageContaining("StepId must contain only lowercase alphanumeric characters and single hyphens");
    }

    @Test
    @DisplayName("Rejects value exceeding 64 characters")
    void rejectsExceedingMaxLength() {
        String longValue = "a".repeat(65);
        assertThatThrownBy(() -> StepId.of(longValue))
                .isInstanceOf(InvalidCookingStepException.class)
                .hasMessage("StepId must not exceed 64 characters");

        String boundary64 = "a".repeat(64);
        assertThat(StepId.of(boundary64).getValue()).hasSize(64);
    }

    @Test
    @DisplayName("Supports equality, hashcode, builder, and toBuilder")
    void supportsEqualityAndBuilder() {
        StepId id1 = StepId.builder().value("step-1").build();
        StepId id2 = StepId.of("step-1");

        assertThat(id1).isEqualTo(id2);
        assertThat(id1.hashCode()).isEqualTo(id2.hashCode());

        StepId modified = id1.toBuilder().value("step-2").build();
        assertThat(modified.getValue()).isEqualTo("step-2");
    }
}
