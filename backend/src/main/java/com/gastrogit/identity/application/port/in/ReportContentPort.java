package com.gastrogit.identity.application.port.in;

import com.gastrogit.identity.domain.model.ContentReport;
import com.gastrogit.identity.domain.model.ReportReason;
import java.util.UUID;

public interface ReportContentPort {

    ContentReport reportRecipe(ReportRecipeCommand command);

    record ReportRecipeCommand(
            UUID reporterUserId, String ownerHandle, String recipeSlug, ReportReason reason, String details) {}
}
