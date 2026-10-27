package com.gastrogit.versioning.application.port.in;

import com.gastrogit.versioning.domain.model.Commit;
import java.util.UUID;

public interface GetCommitPort {

    CommitView getCommit(String ownerHandle, String recipeSlug, String commitRef, UUID requesterId);

    record CommitView(Commit commit, String authorHandle) {}
}
