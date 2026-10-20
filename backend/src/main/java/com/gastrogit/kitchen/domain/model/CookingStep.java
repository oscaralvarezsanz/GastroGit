package com.gastrogit.kitchen.domain.model;

import com.gastrogit.kitchen.domain.exception.InvalidCookingStepException;
import java.util.regex.Pattern;
import lombok.Builder;
import lombok.Value;

@Value
@Builder(toBuilder = true)
public class CookingStep {

    public static final int MAX_INSTRUCTION_LENGTH = 2000;
    public static final int MAX_DURATION_SECONDS = 604_800;

    private static final Pattern WHITESPACE = Pattern.compile("\\s+");

    StepId id;
    int stepNumber;
    String instruction;
    Integer durationSeconds;
    Temperature temperature;

    public CookingStep(
            StepId id, int stepNumber, String instruction, Integer durationSeconds, Temperature temperature) {
        if (id == null) {
            throw new InvalidCookingStepException("Cooking step id must not be null");
        }
        if (stepNumber < 1) {
            throw new InvalidCookingStepException("Step number must be >= 1, got: " + stepNumber);
        }
        if (instruction == null || instruction.isBlank()) {
            throw new InvalidCookingStepException("Cooking step instruction must not be null or blank");
        }

        String normInstruction = WHITESPACE.matcher(instruction.trim()).replaceAll(" ");
        if (normInstruction.contains("|")) {
            throw new InvalidCookingStepException("Cooking step instruction must not contain '|'");
        }
        if (normInstruction.length() > MAX_INSTRUCTION_LENGTH) {
            throw new InvalidCookingStepException("Cooking step instruction must not exceed 2000 characters");
        }

        if (durationSeconds != null && (durationSeconds < 1 || durationSeconds > MAX_DURATION_SECONDS)) {
            throw new InvalidCookingStepException(
                    "Step duration must be between 1 and 604800 seconds, got: " + durationSeconds);
        }

        this.id = id;
        this.stepNumber = stepNumber;
        this.instruction = normInstruction;
        this.durationSeconds = durationSeconds;
        this.temperature = temperature;
    }

    public String toCanonicalString() {
        return stepNumber
                + "|"
                + id.getValue()
                + "|"
                + instruction
                + "|"
                + (durationSeconds != null ? durationSeconds : "")
                + "|"
                + (temperature != null ? temperature.toCanonicalString() : "");
    }
}
