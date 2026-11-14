package com.gastrogit.identity.infrastructure.config;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.concurrent.atomic.AtomicReference;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

class TokenBucketRateLimiterTest {

    @Test
    @DisplayName("consumes 15 tokens and rejects 16th with accurate retryAfterSeconds, then refills after 4s")
    void consumesTokensAndRefillsDeterministically() {
        AtomicReference<Instant> now = new AtomicReference<>(Instant.parse("2026-01-01T00:00:00Z"));
        Clock clock = new Clock() {
            @Override
            public ZoneOffset getZone() {
                return ZoneOffset.UTC;
            }

            @Override
            public Clock withZone(java.time.ZoneId zone) {
                return this;
            }

            @Override
            public Instant instant() {
                return now.get();
            }
        };

        TokenBucketRateLimiter limiter = new TokenBucketRateLimiter(100, clock);
        String key = "auth:127.0.0.1";

        for (int i = 0; i < 15; i++) {
            TokenBucketRateLimiter.RateLimitDecision decision = limiter.tryConsume(key, 15);
            assertThat(decision.allowed()).isTrue();
            assertThat(decision.remainingTokens()).isEqualTo(14L - i);
        }

        TokenBucketRateLimiter.RateLimitDecision rejected = limiter.tryConsume(key, 15);
        assertThat(rejected.allowed()).isFalse();
        assertThat(rejected.retryAfterSeconds()).isEqualTo(4L);

        // Advance clock by 4 seconds: 15 / 60 * 4 = 1.0 token refilled
        now.set(now.get().plusSeconds(4));

        TokenBucketRateLimiter.RateLimitDecision afterRefill = limiter.tryConsume(key, 15);
        assertThat(afterRefill.allowed()).isTrue();
        assertThat(afterRefill.remainingTokens()).isZero();
    }

    @Test
    @DisplayName("evicts oldest entries cleanly when exceeding maxTrackedKeys")
    void evictsOldestEntriesWhenExceedingMaxTrackedKeys() {
        AtomicReference<Instant> now = new AtomicReference<>(Instant.parse("2026-01-01T00:00:00Z"));
        Clock clock = new Clock() {
            @Override
            public ZoneOffset getZone() {
                return ZoneOffset.UTC;
            }

            @Override
            public Clock withZone(java.time.ZoneId zone) {
                return this;
            }

            @Override
            public Instant instant() {
                return now.get();
            }
        };

        TokenBucketRateLimiter limiter = new TokenBucketRateLimiter(3, clock);

        limiter.tryConsume("auth:1", 15);
        now.set(now.get().plusSeconds(1));
        limiter.tryConsume("auth:2", 15);
        now.set(now.get().plusSeconds(1));
        limiter.tryConsume("auth:3", 15);
        now.set(now.get().plusSeconds(1));
        limiter.tryConsume("auth:4", 15);

        assertThat(limiter.trackedKeyCount()).isLessThanOrEqualTo(3);
    }
}
