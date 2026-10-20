package com.gastrogit.kitchen.domain.model;

import com.gastrogit.kitchen.domain.exception.InvalidIngredientException;
import java.util.regex.Pattern;
import lombok.Builder;
import lombok.Value;

@Value
@Builder(toBuilder = true)
public class RecipeIngredient {

    public static final int MAX_NAME_LENGTH = 100;
    public static final int MAX_PREPARATION_LENGTH = 200;

    private static final Pattern WHITESPACE = Pattern.compile("\\s+");

    IngredientSlug slug;
    String name;
    Quantity quantity;
    String preparation;
    boolean optional;
    boolean anchor;

    public RecipeIngredient(
            IngredientSlug slug, String name, Quantity quantity, String preparation, boolean optional, boolean anchor) {
        if (name == null || name.isBlank()) {
            throw new InvalidIngredientException("Ingredient name must not be null or blank");
        }
        String normalizedName = WHITESPACE.matcher(name.trim()).replaceAll(" ");
        if (normalizedName.contains("|")) {
            throw new InvalidIngredientException("Ingredient name must not contain '|'");
        }
        if (normalizedName.length() > MAX_NAME_LENGTH) {
            throw new InvalidIngredientException("Ingredient name must not exceed 100 characters");
        }

        IngredientSlug derivedSlug = IngredientSlug.fromName(normalizedName);
        this.slug = (slug != null) ? slug : derivedSlug;

        if (quantity == null) {
            throw new InvalidIngredientException("Ingredient quantity must not be null");
        }

        String resolvedPreparation = null;
        if (preparation != null) {
            String normPrep = WHITESPACE.matcher(preparation.trim()).replaceAll(" ");
            if (!normPrep.isEmpty()) {
                if (normPrep.contains("|")) {
                    throw new InvalidIngredientException("Ingredient preparation must not contain '|'");
                }
                if (normPrep.length() > MAX_PREPARATION_LENGTH) {
                    throw new InvalidIngredientException("Ingredient preparation must not exceed 200 characters");
                }
                resolvedPreparation = normPrep;
            }
        }

        if (anchor) {
            if (!(quantity instanceof MeasuredQuantity)) {
                throw new InvalidIngredientException("Anchor ingredient must have a measured quantity");
            }
            if (optional) {
                throw new InvalidIngredientException("Anchor ingredient cannot be optional");
            }
        }

        this.name = normalizedName;
        this.quantity = quantity;
        this.preparation = resolvedPreparation;
        this.optional = optional;
        this.anchor = anchor;
    }

    public String toCanonicalString() {
        return slug.getValue()
                + "|"
                + name
                + "|"
                + quantity.toCanonicalString()
                + "|"
                + (preparation != null ? preparation : "")
                + "|opt="
                + optional
                + "|anchor="
                + anchor;
    }
}
