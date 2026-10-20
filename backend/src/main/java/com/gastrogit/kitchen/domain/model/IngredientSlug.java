package com.gastrogit.kitchen.domain.model;

import com.gastrogit.kitchen.domain.exception.InvalidIngredientException;
import java.text.Normalizer;
import java.util.Locale;
import java.util.regex.Pattern;
import lombok.Builder;
import lombok.Value;

@Value
@Builder(toBuilder = true)
public class IngredientSlug {

    public static final int MAX_LENGTH = 100;

    private static final Pattern COMBINING_MARKS = Pattern.compile("(?U)\\p{M}+");
    private static final Pattern NON_ALPHANUMERIC = Pattern.compile("[^a-z0-9]+");
    private static final Pattern LEADING_TRAILING_HYPHENS = Pattern.compile("^-+|-+$");

    String value;

    public IngredientSlug(String value) {
        if (value == null || value.isBlank()) {
            throw new InvalidIngredientException("Ingredient slug input must not be null or blank");
        }

        String replaced = value.replace("ß", "ss")
                .replace("ẞ", "ss")
                .replace("æ", "ae")
                .replace("Æ", "ae")
                .replace("œ", "oe")
                .replace("Œ", "oe")
                .replace("ø", "o")
                .replace("Ø", "o")
                .replace("ł", "l")
                .replace("Ł", "l");

        String decomposed = Normalizer.normalize(replaced, Normalizer.Form.NFD);
        String withoutMarks = COMBINING_MARKS.matcher(decomposed).replaceAll("");
        String lower = withoutMarks.toLowerCase(Locale.ROOT);
        String hyphenated = NON_ALPHANUMERIC.matcher(lower).replaceAll("-");
        String slug = LEADING_TRAILING_HYPHENS.matcher(hyphenated).replaceAll("");

        if (slug.isEmpty()) {
            throw new InvalidIngredientException("Ingredient slug must contain at least one alphanumeric character");
        }
        if (slug.length() > MAX_LENGTH) {
            throw new InvalidIngredientException("Ingredient slug must not exceed 100 characters");
        }

        this.value = slug;
    }

    public static IngredientSlug of(String value) {
        return new IngredientSlug(value);
    }

    public static IngredientSlug fromName(String name) {
        return new IngredientSlug(name);
    }
}
