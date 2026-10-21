package com.gastrogit.versioning.domain.model;

import com.gastrogit.versioning.domain.exception.InvalidRecipeException;
import java.time.Instant;
import java.util.UUID;
import java.util.regex.Pattern;
import lombok.Builder;
import lombok.Value;

@Value
@Builder(toBuilder = true)
public class Recipe {

    public static final int MAX_NAME_LENGTH = 120;
    public static final int MAX_DESCRIPTION_LENGTH = 500;

    private static final Pattern WHITESPACE = Pattern.compile("\\s+");

    UUID id;
    UUID ownerId;
    String name;
    RecipeSlug slug;
    String description;
    RecipeVisibility visibility;
    UUID defaultBranchId;
    UUID forkedFromRecipeId;
    Instant createdAt;

    public Recipe(
            UUID id,
            UUID ownerId,
            String name,
            RecipeSlug slug,
            String description,
            RecipeVisibility visibility,
            UUID defaultBranchId,
            UUID forkedFromRecipeId,
            Instant createdAt) {
        if (id == null) {
            throw new InvalidRecipeException("Recipe id must not be null");
        }
        if (ownerId == null) {
            throw new InvalidRecipeException("Recipe ownerId must not be null");
        }
        if (name == null || name.isBlank()) {
            throw new InvalidRecipeException("Recipe name must not be null or blank");
        }

        String normName = WHITESPACE.matcher(name.trim()).replaceAll(" ");
        if (normName.length() > MAX_NAME_LENGTH) {
            throw new InvalidRecipeException("Recipe name must not exceed 120 characters");
        }

        RecipeSlug derivedSlug = RecipeSlug.fromName(normName);

        String resolvedDescription = null;
        if (description != null) {
            String normDescription = WHITESPACE.matcher(description.trim()).replaceAll(" ");
            if (!normDescription.isEmpty()) {
                if (normDescription.length() > MAX_DESCRIPTION_LENGTH) {
                    throw new InvalidRecipeException("Recipe description must not exceed 500 characters");
                }
                resolvedDescription = normDescription;
            }
        }

        if (visibility == null) {
            throw new InvalidRecipeException("Recipe visibility must not be null");
        }
        if (createdAt == null) {
            throw new InvalidRecipeException("Recipe createdAt must not be null");
        }
        if (forkedFromRecipeId != null && forkedFromRecipeId.equals(id)) {
            throw new InvalidRecipeException("Recipe cannot be forked from itself");
        }

        this.id = id;
        this.ownerId = ownerId;
        this.name = normName;
        this.slug = slug == null ? derivedSlug : slug;
        this.description = resolvedDescription;
        this.visibility = visibility;
        this.defaultBranchId = defaultBranchId;
        this.forkedFromRecipeId = forkedFromRecipeId;
        this.createdAt = createdAt;
    }

    public boolean isPublic() {
        return visibility == RecipeVisibility.PUBLIC;
    }

    public boolean isOwnedBy(UUID userId) {
        return userId != null && ownerId.equals(userId);
    }

    public boolean isVisibleTo(UUID requesterId) {
        return isPublic() || isOwnedBy(requesterId);
    }

    public boolean isFork() {
        return forkedFromRecipeId != null;
    }

    public Recipe withVisibility(RecipeVisibility newVisibility) {
        if (newVisibility == null) {
            throw new InvalidRecipeException("Recipe visibility must not be null");
        }
        return this.toBuilder().visibility(newVisibility).build();
    }

    public Recipe withDefaultBranchId(UUID branchId) {
        if (branchId == null) {
            throw new InvalidRecipeException("Default branch id must not be null");
        }
        return this.toBuilder().defaultBranchId(branchId).build();
    }
}
