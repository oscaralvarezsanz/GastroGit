package com.gastrogit.identity.application.port.in;

import com.gastrogit.identity.domain.model.ContentReport;
import com.gastrogit.identity.domain.model.ReportReason;
import com.gastrogit.identity.domain.model.ReportTargetType;
import java.util.UUID;

public interface ReportContentPort {

    ContentReport reportRecipe(ReportRecipeCommand command);

    record ReportRecipeCommand(
            UUID reporterUserId,
            String ownerHandle,
            String recipeSlug,
            ReportReason reason,
            String details,
            ReportTargetType targetType) {

        public ReportRecipeCommand(
                UUID reporterUserId, String ownerHandle, String recipeSlug, ReportReason reason, String details) {
            this(reporterUserId, ownerHandle, recipeSlug, reason, details, ReportTargetType.RECIPE);
        }
    }
}
