package com.gastrogit.versioning.application.port.in;

import com.gastrogit.versioning.domain.model.Branch;
import com.gastrogit.versioning.domain.model.Commit;
import java.util.List;
import java.util.UUID;

public interface GetCommitHistoryPort {

    CommitHistoryPage getHistory(HistoryQuery query);

    record HistoryQuery(
            String ownerHandle,
            String recipeSlug,
            UUID requesterId,
            String branchName,
            boolean firstParentOnly,
            String cursor,
            int limit) {}

    record CommitSummaryView(Commit commit, String authorHandle) {}

    record CommitHistoryPage(
            List<CommitSummaryView> items,
            List<Branch> branches,
            String nextCursor,
            boolean hasMore) {}
}
