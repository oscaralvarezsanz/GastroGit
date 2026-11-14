package com.gastrogit.identity.application.port.out;

import com.gastrogit.identity.domain.model.UserDataExport.ExportedRecipeData;
import java.util.List;
import java.util.UUID;

public interface UserDataExportRepository {

    List<ExportedRecipeData> findExportedRecipesByOwnerId(UUID ownerId);
}
