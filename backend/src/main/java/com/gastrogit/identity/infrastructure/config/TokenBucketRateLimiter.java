package com.gastrogit.identity.infrastructure.config;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Comparator;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

/**
 * Thread-safe, bounded in-memory token-bucket rate limiter.
 */
@Component
public class TokenBucketRateLimiter {

    private static final Duration STALE_BUCKET_AGE = Duration.ofMinutes(2);

    private final ConcurrentHashMap<String, Bucket> buckets = new ConcurrentHashMap<>();
    private final int maxTrackedKeys;
    private final Clock clock;

    @Autowired
    public TokenBucketRateLimiter(RateLimitProperties properties) {
        this(properties.maxTrackedKeys(), Clock.systemUTC());
    }

    public TokenBucketRateLimiter(int maxTrackedKeys, Clock clock) {
        if (maxTrackedKeys <= 0) {
            throw new IllegalArgumentException("maxTrackedKeys must be positive");
        }
        this.maxTrackedKeys = maxTrackedKeys;
        this.clock = clock;
    }

    public RateLimitDecision tryConsume(String bucketKey, int capacityPerMinute) {
        if (capacityPerMinute <= 0) {
            throw new IllegalArgumentException("capacityPerMinute must be positive");
        }
        Instant now = clock.instant();
        if (buckets.size() >= maxTrackedKeys && !buckets.containsKey(bucketKey)) {
            evictIfNeeded(now);
        }

        Bucket bucket = buckets.computeIfAbsent(bucketKey, k -> new Bucket(capacityPerMinute, now));
        double refillRatePerSecond = capacityPerMinute / 60.0;

        synchronized (bucket) {
            long elapsedNanos =
                    Math.max(0L, Duration.between(bucket.lastRefill, now).toNanos());
            double refill = (elapsedNanos / 1_000_000_000.0) * refillRatePerSecond;
            bucket.tokens = Math.min(capacityPerMinute, bucket.tokens + refill);
            bucket.lastRefill = now;

            if (bucket.tokens >= 1.0) {
                bucket.tokens -= 1.0;
                return RateLimitDecision.allowed((long) Math.floor(bucket.tokens));
            }

            long retryAfterSeconds = Math.max(1L, (long) Math.ceil((1.0 - bucket.tokens) / refillRatePerSecond));
            return RateLimitDecision.rejected(retryAfterSeconds);
        }
    }

    int trackedKeyCount() {
        return buckets.size();
    }

    private void evictIfNeeded(Instant now) {
        buckets.entrySet().removeIf(entry -> {
            Bucket b = entry.getValue();
            synchronized (b) {
                return Duration.between(b.lastRefill, now).compareTo(STALE_BUCKET_AGE) >= 0;
            }
        });

        while (buckets.size() >= maxTrackedKeys) {
            String oldestKey = buckets.entrySet().stream()
                    .min(Comparator.comparing(e -> e.getValue().lastRefillSnapshot()))
                    .map(Map.Entry::getKey)
                    .orElse(null);
            if (oldestKey == null) {
                break;
            }
            buckets.remove(oldestKey);
        }
    }

    public record RateLimitDecision(boolean allowed, long remainingTokens, long retryAfterSeconds) {

        public static RateLimitDecision allowed(long remainingTokens) {
            return new RateLimitDecision(true, remainingTokens, 0L);
        }

        public static RateLimitDecision rejected(long retryAfterSeconds) {
            return new RateLimitDecision(false, 0L, retryAfterSeconds);
        }
    }

    private static final class Bucket {
        private double tokens;
        private Instant lastRefill;

        private Bucket(double initialTokens, Instant lastRefill) {
            this.tokens = initialTokens;
            this.lastRefill = lastRefill;
        }

        private synchronized Instant lastRefillSnapshot() {
            return lastRefill;
        }
    }
}
