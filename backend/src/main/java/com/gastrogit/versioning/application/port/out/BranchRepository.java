package com.gastrogit.versioning.application.port.out;

import com.gastrogit.versioning.domain.model.Branch;
import com.gastrogit.versioning.domain.model.BranchName;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface BranchRepository {

    Branch save(Branch branch);

    Optional<Branch> findById(UUID id);

    Optional<Branch> findByRecipeIdAndName(UUID recipeId, BranchName name);

    List<Branch> findAllByRecipeId(UUID recipeId);

    Branch updateHeadCas(Branch branch, UUID expectedHeadCommitId, UUID newHeadCommitId);

    void deleteById(UUID id);
}
