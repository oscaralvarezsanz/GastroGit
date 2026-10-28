package com.gastrogit.versioning.application.port.in;

import com.gastrogit.versioning.domain.model.Branch;
import java.util.UUID;

public interface CreateBranchPort {

    Branch createBranch(
            String ownerHandle, String recipeSlug, UUID requesterId, String branchName, UUID sourceCommitId);
}
