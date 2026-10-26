package com.gastrogit.versioning.application.port.out;

import com.gastrogit.versioning.domain.model.Recipe;
import com.gastrogit.versioning.domain.model.RecipeSlug;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface RecipeRepository {

    Recipe save(Recipe recipe);

    Optional<Recipe> findById(UUID id);

    Optional<Recipe> findByOwnerIdAndSlug(UUID ownerId, RecipeSlug slug);

    boolean existsByOwnerIdAndSlug(UUID ownerId, RecipeSlug slug);

    List<Recipe> findByOwnerId(UUID ownerId, Instant cursorCreatedAt, UUID cursorId, int limit);

    List<Recipe> findPublicByOwnerId(UUID ownerId, Instant cursorCreatedAt, UUID cursorId, int limit);

    void deleteById(UUID id);
}
