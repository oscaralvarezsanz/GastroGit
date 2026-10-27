package com.gastrogit.versioning.application.port.in;

import java.util.UUID;

public interface DeleteBranchPort {

    void deleteBranch(String ownerHandle, String recipeSlug, UUID requesterId, String branchName);
}
