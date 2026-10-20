package com.gastrogit.kitchen.domain.model;

import com.gastrogit.kitchen.domain.exception.InvalidRecipeSnapshotException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.Comparator;
import java.util.HashSet;
import java.util.HexFormat;
import java.util.List;
import java.util.Optional;
import java.util.Set;
import lombok.Builder;
import lombok.Value;

@Value
@Builder(toBuilder = true)
public class RecipeSnapshot {

    List<RecipeIngredient> ingredients;
    List<CookingStep> steps;
    CookingMetadata metadata;

    public RecipeSnapshot(List<RecipeIngredient> ingredients, List<CookingStep> steps, CookingMetadata metadata) {
        if (metadata == null) {
            throw new InvalidRecipeSnapshotException("Metadata must not be null");
        }

        if (ingredients == null || ingredients.isEmpty()) {
            throw new InvalidRecipeSnapshotException("Recipe snapshot must contain at least one ingredient");
        }

        Set<IngredientSlug> seenSlugs = new HashSet<>();
        int anchorCount = 0;
        for (RecipeIngredient ingredient : ingredients) {
            if (ingredient == null) {
                throw new InvalidRecipeSnapshotException("Recipe snapshot ingredients must not contain null elements");
            }
            if (!seenSlugs.add(ingredient.getSlug())) {
                throw new InvalidRecipeSnapshotException("Duplicate ingredient slug in snapshot: "
                        + ingredient.getSlug().getValue());
            }
            if (ingredient.isAnchor()) {
                anchorCount++;
            }
        }
        if (anchorCount > 1) {
            throw new InvalidRecipeSnapshotException("Recipe snapshot may have at most one anchor ingredient");
        }

        if (steps == null || steps.isEmpty()) {
            throw new InvalidRecipeSnapshotException("Recipe snapshot must contain at least one cooking step");
        }

        Set<StepId> seenStepIds = new HashSet<>();
        for (int i = 0; i < steps.size(); i++) {
            CookingStep step = steps.get(i);
            if (step == null) {
                throw new InvalidRecipeSnapshotException("Recipe snapshot steps must not contain null elements");
            }
            if (!seenStepIds.add(step.getId())) {
                throw new InvalidRecipeSnapshotException(
                        "Duplicate step id in snapshot: " + step.getId().getValue());
            }
            int expectedStepNumber = i + 1;
            if (step.getStepNumber() != expectedStepNumber) {
                throw new InvalidRecipeSnapshotException(
                        "Cooking steps must be numbered contiguously starting at 1, expected "
                                + expectedStepNumber
                                + " but got "
                                + step.getStepNumber());
            }
        }

        this.ingredients = List.copyOf(ingredients);
        this.steps = List.copyOf(steps);
        this.metadata = metadata;
    }

    public Optional<RecipeIngredient> findAnchorIngredient() {
        return ingredients.stream().filter(RecipeIngredient::isAnchor).findFirst();
    }

    public Optional<RecipeIngredient> findIngredient(IngredientSlug slug) {
        if (slug == null) {
            return Optional.empty();
        }
        return ingredients.stream().filter(i -> i.getSlug().equals(slug)).findFirst();
    }

    public String toCanonicalString() {
        StringBuilder sb = new StringBuilder("v1\n");
        sb.append("META|").append(metadata.toCanonicalString());
        ingredients.stream()
                .sorted(Comparator.comparing(i -> i.getSlug().getValue()))
                .forEach(i -> sb.append("\nING|").append(i.toCanonicalString()));
        for (CookingStep step : steps) {
            sb.append("\nSTEP|").append(step.toCanonicalString());
        }
        return sb.toString();
    }

    public String calculateHash() {
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            byte[] hash = digest.digest(toCanonicalString().getBytes(StandardCharsets.UTF_8));
            return HexFormat.of().formatHex(hash);
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException("SHA-256 message digest algorithm not available", e);
        }
    }
}
