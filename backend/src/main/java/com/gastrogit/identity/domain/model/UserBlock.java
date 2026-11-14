package com.gastrogit.identity.domain.model;

import com.gastrogit.identity.domain.exception.InvalidUserException;
import java.time.Instant;
import java.util.UUID;
import lombok.Builder;
import lombok.Value;

@Value
@Builder(toBuilder = true)
public class UserBlock {

    UUID blockerUserId;
    UUID blockedUserId;
    Instant createdAt;

    public UserBlock(UUID blockerUserId, UUID blockedUserId, Instant createdAt) {
        if (blockerUserId == null) {
            throw new InvalidUserException("Blocker user id must not be null");
        }
        if (blockedUserId == null) {
            throw new InvalidUserException("Blocked user id must not be null");
        }
        if (createdAt == null) {
            throw new InvalidUserException("Block createdAt must not be null");
        }
        if (blockerUserId.equals(blockedUserId)) {
            throw new InvalidUserException("User cannot block themselves");
        }

        this.blockerUserId = blockerUserId;
        this.blockedUserId = blockedUserId;
        this.createdAt = createdAt;
    }
}
