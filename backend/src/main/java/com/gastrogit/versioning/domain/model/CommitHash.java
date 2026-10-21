package com.gastrogit.versioning.domain.model;

import com.gastrogit.kitchen.domain.model.RecipeSnapshot;
import com.gastrogit.versioning.domain.exception.InvalidCommitException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.HexFormat;
import java.util.Locale;
import java.util.regex.Pattern;
import lombok.Builder;
import lombok.Value;

@Value
@Builder(toBuilder = true)
public class CommitHash {

    public static final int HASH_LENGTH = 64;
    public static final int SHORT_HASH_LENGTH = 8;

    private static final Pattern HASH_PATTERN = Pattern.compile("^[0-9a-f]{64}$");

    String value;

    public CommitHash(String value) {
        if (value == null || value.isBlank()) {
            throw new InvalidCommitException("CommitHash must not be null or blank");
        }
        String normalized = value.trim().toLowerCase(Locale.ROOT);
        if (!HASH_PATTERN.matcher(normalized).matches()) {
            throw new InvalidCommitException(
                    "CommitHash must be a 64-character hexadecimal SHA-256 string, got: " + value);
        }
        this.value = normalized;
    }

    public String shortHash() {
        return value.substring(0, SHORT_HASH_LENGTH);
    }

    public static CommitHash of(String value) {
        return new CommitHash(value);
    }

    public static CommitHash calculate(RecipeSnapshot snapshot, CommitHash parentHash, CommitHash mergeParentHash) {
        if (snapshot == null) {
            throw new InvalidCommitException("Snapshot must not be null when calculating CommitHash");
        }
        if (parentHash == null && mergeParentHash != null) {
            throw new InvalidCommitException(
                    "Cannot calculate CommitHash with mergeParentHash when parentHash is null");
        }

        String payload = "v1\n"
                + "PARENT|" + (parentHash != null ? parentHash.getValue() : "") + "\n"
                + "MERGE_PARENT|" + (mergeParentHash != null ? mergeParentHash.getValue() : "") + "\n"
                + "SNAPSHOT|" + snapshot.calculateHash();

        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            byte[] hash = digest.digest(payload.getBytes(StandardCharsets.UTF_8));
            return CommitHash.of(HexFormat.of().formatHex(hash));
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException("SHA-256 message digest algorithm not available", e);
        }
    }
}
