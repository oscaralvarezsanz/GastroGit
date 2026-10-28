package com.gastrogit.versioning.application.port.in;

import com.gastrogit.versioning.domain.model.Branch;
import java.util.List;
import java.util.UUID;

public interface ListBranchesPort {

    List<Branch> listBranches(String ownerHandle, String recipeSlug, UUID requesterId);
}
