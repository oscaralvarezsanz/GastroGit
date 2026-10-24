package com.gastrogit.versioning.infrastructure.out.persistence;

import java.util.Objects;
import java.util.UUID;

public final class LtreePathHelper {

    private LtreePathHelper() {}

    public static String toLabel(UUID commitId) {
        Objects.requireNonNull(commitId, "commitId must not be null");
        return "c_" + commitId.toString().replace("-", "");
    }

    public static String childPath(String parentPath, UUID childCommitId) {
        Objects.requireNonNull(parentPath, "parentPath must not be null");
        return parentPath + "." + toLabel(childCommitId);
    }
}
