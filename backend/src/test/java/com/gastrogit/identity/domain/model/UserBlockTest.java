package com.gastrogit.identity.domain.model;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.gastrogit.identity.domain.exception.InvalidUserException;
import java.time.Instant;
import java.util.UUID;
import org.junit.jupiter.api.Test;

class UserBlockTest {

    @Test
    void shouldCreateBlockForDistinctUsers() {
        UUID blocker = UUID.randomUUID();
        UUID blocked = UUID.randomUUID();
        Instant now = Instant.now();

        UserBlock block = new UserBlock(blocker, blocked, now);

        assertThat(block.getBlockerUserId()).isEqualTo(blocker);
        assertThat(block.getBlockedUserId()).isEqualTo(blocked);
        assertThat(block.getCreatedAt()).isEqualTo(now);
    }

    @Test
    void shouldRejectSelfBlock() {
        UUID userId = UUID.randomUUID();
        Instant now = Instant.now();

        assertThatThrownBy(() -> new UserBlock(userId, userId, now))
                .isInstanceOf(InvalidUserException.class)
                .hasMessageContaining("cannot block themselves");
    }
}
