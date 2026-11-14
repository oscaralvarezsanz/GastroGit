package com.gastrogit.identity.application.port.out;

import com.gastrogit.identity.domain.model.ContentReport;
import java.util.Optional;
import java.util.UUID;

public interface ContentReportRepository {

    Optional<PublicRecipeTarget> findPublicRecipeTarget(String ownerHandle, String recipeSlug);

    ContentReport save(ContentReport report);

    record PublicRecipeTarget(UUID recipeId, UUID ownerId) {}
}
