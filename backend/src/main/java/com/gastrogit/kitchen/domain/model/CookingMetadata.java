package com.gastrogit.kitchen.domain.model;

import com.gastrogit.kitchen.domain.exception.InvalidRecipeSnapshotException;
import java.util.regex.Pattern;
import lombok.Builder;
import lombok.Value;

@Value
@Builder(toBuilder = true)
public class CookingMetadata {

    public static final int MIN_SERVINGS = 1;
    public static final int MAX_SERVINGS = 100;
    public static final int MAX_TIME_MINUTES = 10_080;
    public static final int MAX_NOTES_LENGTH = 1000;

    private static final Pattern WHITESPACE = Pattern.compile("\\s+");

    int servings;
    int prepTimeMinutes;
    int cookTimeMinutes;
    Difficulty difficulty;
    String notes;

    public CookingMetadata(
            int servings, int prepTimeMinutes, int cookTimeMinutes, Difficulty difficulty, String notes) {
        if (servings < MIN_SERVINGS || servings > MAX_SERVINGS) {
            throw new InvalidRecipeSnapshotException("Servings must be between 1 and 100, got: " + servings);
        }
        if (prepTimeMinutes < 0 || prepTimeMinutes > MAX_TIME_MINUTES) {
            throw new InvalidRecipeSnapshotException(
                    "Prep time must be between 0 and " + MAX_TIME_MINUTES + " minutes, got: " + prepTimeMinutes);
        }
        if (cookTimeMinutes < 0 || cookTimeMinutes > MAX_TIME_MINUTES) {
            throw new InvalidRecipeSnapshotException(
                    "Cook time must be between 0 and " + MAX_TIME_MINUTES + " minutes, got: " + cookTimeMinutes);
        }
        if (prepTimeMinutes + cookTimeMinutes <= 0) {
            throw new InvalidRecipeSnapshotException("Total time (prep + cook) must be greater than 0 minutes");
        }
        if (difficulty == null) {
            throw new InvalidRecipeSnapshotException("Difficulty must not be null");
        }

        String resolvedNotes = null;
        if (notes != null) {
            String normNotes = WHITESPACE.matcher(notes.trim()).replaceAll(" ");
            if (!normNotes.isEmpty()) {
                if (normNotes.contains("|")) {
                    throw new InvalidRecipeSnapshotException("Metadata notes must not contain '|'");
                }
                if (normNotes.length() > MAX_NOTES_LENGTH) {
                    throw new InvalidRecipeSnapshotException(
                            "Metadata notes must not exceed " + MAX_NOTES_LENGTH + " characters");
                }
                resolvedNotes = normNotes;
            }
        }

        this.servings = servings;
        this.prepTimeMinutes = prepTimeMinutes;
        this.cookTimeMinutes = cookTimeMinutes;
        this.difficulty = difficulty;
        this.notes = resolvedNotes;
    }

    public int getTotalTimeMinutes() {
        return prepTimeMinutes + cookTimeMinutes;
    }

    public String toCanonicalString() {
        return servings
                + "|"
                + prepTimeMinutes
                + "|"
                + cookTimeMinutes
                + "|"
                + difficulty.name()
                + "|"
                + (notes != null ? notes : "");
    }
}
