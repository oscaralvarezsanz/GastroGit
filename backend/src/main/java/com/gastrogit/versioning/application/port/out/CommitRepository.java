package com.gastrogit.versioning.application.port.out;

import com.gastrogit.versioning.domain.model.Commit;
import com.gastrogit.versioning.domain.model.CommitHash;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface CommitRepository {

    Commit saveRoot(Commit rootCommit);

    Commit saveChild(Commit childCommit);

    Commit saveMerge(Commit mergeCommit);

    Optional<Commit> findById(UUID id);

    Optional<Commit> findByRecipeIdAndHash(UUID recipeId, CommitHash hash);

    List<Commit> findAllByRecipeId(UUID recipeId);

    List<Commit> findFirstParentHistory(UUID recipeId, UUID headCommitId, int offset, int limit);
}
