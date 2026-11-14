package com.gastrogit.identity.infrastructure.config;

import io.micrometer.core.instrument.MeterRegistry;
import io.micrometer.core.instrument.simple.SimpleMeterRegistry;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.time.Instant;
import java.util.Set;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.security.authentication.AnonymousAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.filter.OncePerRequestFilter;

/**
 * Enforces token-bucket rate limits on authentication and mutating API endpoints,
 * returning RFC 9457 Problem Details {@code 429 Too Many Requests} on exhaustion.
 */
public class RateLimitFilter extends OncePerRequestFilter {

    private static final Set<String> MUTATING_METHODS = Set.of("POST", "PUT", "PATCH", "DELETE");

    private final TokenBucketRateLimiter rateLimiter;
    private final RateLimitProperties properties;
    private final MeterRegistry meterRegistry;

    public RateLimitFilter(TokenBucketRateLimiter rateLimiter, RateLimitProperties properties) {
        this(rateLimiter, properties, new SimpleMeterRegistry());
    }

    public RateLimitFilter(
            TokenBucketRateLimiter rateLimiter, RateLimitProperties properties, MeterRegistry meterRegistry) {
        this.rateLimiter = rateLimiter;
        this.properties = properties;
        this.meterRegistry = meterRegistry;
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain filterChain)
            throws ServletException, IOException {
        if (!Boolean.TRUE.equals(properties.enabled())) {
            filterChain.doFilter(request, response);
            return;
        }

        String path = request.getRequestURI();
        String method = request.getMethod();

        String bucketKey;
        String bucketTag;
        int limitPerMinute;

        if (path != null && path.startsWith("/api/v1/auth/")) {
            bucketKey = "auth:" + resolveClientIp(request);
            bucketTag = "auth";
            limitPerMinute = properties.authRequestsPerMinute();
        } else if (path != null && path.startsWith("/api/v1/") && MUTATING_METHODS.contains(method)) {
            bucketKey = "write:" + resolvePrincipalOrIp(request);
            bucketTag = "write";
            limitPerMinute = properties.writeRequestsPerMinute();
        } else {
            filterChain.doFilter(request, response);
            return;
        }

        TokenBucketRateLimiter.RateLimitDecision decision = rateLimiter.tryConsume(bucketKey, limitPerMinute);
        if (decision.allowed()) {
            filterChain.doFilter(request, response);
            return;
        }

        meterRegistry
                .counter("gastrogit.ratelimit.rejected", "bucket", bucketTag)
                .increment();
        writeRateLimitExceededResponse(request, response, decision.retryAfterSeconds());
    }

    private static void writeRateLimitExceededResponse(
            HttpServletRequest request, HttpServletResponse response, long retryAfterSeconds) throws IOException {
        response.setStatus(HttpStatus.TOO_MANY_REQUESTS.value());
        response.setHeader("Retry-After", String.valueOf(retryAfterSeconds));
        response.setContentType(MediaType.APPLICATION_PROBLEM_JSON_VALUE);

        String uri = escapeJson(request.getRequestURI());
        String json = "{\"type\":\"about:blank\","
                + "\"title\":\"Too Many Requests\","
                + "\"status\":429,"
                + "\"detail\":\"Rate limit exceeded. Please retry later.\","
                + "\"instance\":\"" + uri + "\","
                + "\"errorCode\":\"RATE_LIMIT_EXCEEDED\","
                + "\"retryAfterSeconds\":" + retryAfterSeconds + ","
                + "\"timestamp\":\"" + Instant.now() + "\"}";
        response.getWriter().write(json);
    }

    private static String resolvePrincipalOrIp(HttpServletRequest request) {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth != null
                && auth.isAuthenticated()
                && !(auth instanceof AnonymousAuthenticationToken)
                && auth.getName() != null
                && !auth.getName().isBlank()) {
            return "user:" + auth.getName();
        }
        return "ip:" + resolveClientIp(request);
    }

    private static String resolveClientIp(HttpServletRequest request) {
        String forwardedFor = request.getHeader("X-Forwarded-For");
        if (forwardedFor != null && !forwardedFor.isBlank()) {
            int commaIdx = forwardedFor.indexOf(',');
            String first = commaIdx >= 0 ? forwardedFor.substring(0, commaIdx) : forwardedFor;
            if (!first.isBlank()) {
                return first.trim();
            }
        }
        String remoteAddr = request.getRemoteAddr();
        return remoteAddr != null ? remoteAddr : "unknown";
    }

    private static String escapeJson(String s) {
        if (s == null) {
            return "";
        }
        return s.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}
