package com.gastrogit.identity.infrastructure.config;

import io.micrometer.core.instrument.MeterRegistry;
import io.micrometer.core.instrument.simple.SimpleMeterRegistry;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.time.Instant;
import java.util.List;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.config.Customizer;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.annotation.web.configurers.AbstractHttpConfigurer;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.core.AuthenticationException;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.oauth2.server.resource.web.authentication.BearerTokenAuthenticationFilter;
import org.springframework.security.web.AuthenticationEntryPoint;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.access.AccessDeniedHandler;
import org.springframework.security.web.header.writers.ReferrerPolicyHeaderWriter;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.CorsConfigurationSource;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;

@Configuration
@EnableWebSecurity
@EnableConfigurationProperties({CorsProperties.class, RateLimitProperties.class})
public class SecurityConfig {

    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    @Bean
    public AuthenticationEntryPoint problemDetailAuthenticationEntryPoint() {
        return (HttpServletRequest request, HttpServletResponse response, AuthenticationException authException) -> {
            response.setStatus(HttpStatus.UNAUTHORIZED.value());
            response.setContentType(MediaType.APPLICATION_PROBLEM_JSON_VALUE);

            String uri = escapeJson(request.getRequestURI());
            String json = "{\"type\":\"about:blank\","
                    + "\"title\":\"Authentication Failed\","
                    + "\"status\":401,"
                    + "\"detail\":\"Full authentication is required to access this resource\","
                    + "\"instance\":\"" + uri + "\","
                    + "\"errorCode\":\"AUTHENTICATION_FAILED\","
                    + "\"timestamp\":\"" + Instant.now() + "\"}";
            response.getWriter().write(json);
        };
    }

    @Bean
    public AccessDeniedHandler problemDetailAccessDeniedHandler() {
        return (HttpServletRequest request,
                HttpServletResponse response,
                AccessDeniedException accessDeniedException) -> {
            response.setStatus(HttpStatus.FORBIDDEN.value());
            response.setContentType(MediaType.APPLICATION_PROBLEM_JSON_VALUE);

            String uri = escapeJson(request.getRequestURI());
            String json = "{\"type\":\"about:blank\","
                    + "\"title\":\"Access Denied\","
                    + "\"status\":403,"
                    + "\"detail\":\"Access is denied\","
                    + "\"instance\":\"" + uri + "\","
                    + "\"errorCode\":\"ACCESS_DENIED\","
                    + "\"timestamp\":\"" + Instant.now() + "\"}";
            response.getWriter().write(json);
        };
    }

    @Bean
    public CorsConfigurationSource corsConfigurationSource(CorsProperties corsProperties) {
        CorsConfiguration configuration = new CorsConfiguration();
        configuration.setAllowedOriginPatterns(corsProperties.allowedOriginPatterns());
        configuration.setAllowedMethods(List.of("GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"));
        configuration.setAllowedHeaders(List.of("*"));
        configuration.setExposedHeaders(List.of("Retry-After", "X-Request-Id"));
        configuration.setAllowCredentials(true);

        UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
        source.registerCorsConfiguration("/**", configuration);
        return source;
    }

    @Bean
    public SecurityFilterChain securityFilterChain(
            HttpSecurity http,
            AuthenticationEntryPoint authenticationEntryPoint,
            AccessDeniedHandler accessDeniedHandler,
            CorsConfigurationSource corsConfigurationSource,
            TokenBucketRateLimiter tokenBucketRateLimiter,
            RateLimitProperties rateLimitProperties,
            ObjectProvider<MeterRegistry> meterRegistryProvider)
            throws Exception {
        RateLimitFilter rateLimitFilter = new RateLimitFilter(
                tokenBucketRateLimiter,
                rateLimitProperties,
                meterRegistryProvider.getIfAvailable(SimpleMeterRegistry::new));
        return http.csrf(AbstractHttpConfigurer::disable)
                .cors(cors -> cors.configurationSource(corsConfigurationSource))
                .headers(headers -> headers.contentTypeOptions(Customizer.withDefaults())
                        .frameOptions(frame -> frame.deny())
                        .referrerPolicy(referrer -> referrer.policy(
                                ReferrerPolicyHeaderWriter.ReferrerPolicy.STRICT_ORIGIN_WHEN_CROSS_ORIGIN))
                        .permissionsPolicyHeader(
                                permissions -> permissions.policy("camera=(), microphone=(), geolocation=()"))
                        .contentSecurityPolicy(
                                csp -> csp.policyDirectives("default-src 'none'; frame-ancestors 'none'")))
                .sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .authorizeHttpRequests(auth -> auth
                        // Public auth endpoints
                        .requestMatchers(
                                HttpMethod.POST,
                                "/api/v1/auth/register",
                                "/api/v1/auth/login",
                                "/api/v1/auth/refresh",
                                "/api/v1/auth/logout")
                        .permitAll()
                        // Public actuator endpoints
                        .requestMatchers("/actuator/health/**", "/actuator/info")
                        .permitAll()
                        // Public client policy endpoint
                        .requestMatchers(HttpMethod.GET, "/api/v1/meta/client-policy")
                        .permitAll()
                        // Public explore endpoints
                        .requestMatchers(HttpMethod.GET, "/api/v1/explore/**")
                        .permitAll()
                        // Protected users profile/delete/blocks/export: must precede /api/v1/users/*
                        .requestMatchers("/api/v1/users/me", "/api/v1/users/me/**")
                        .authenticated()
                        // Protected moderation reports
                        .requestMatchers(HttpMethod.POST, "/api/v1/reports")
                        .authenticated()
                        // Public user profiles
                        .requestMatchers(HttpMethod.GET, "/api/v1/users/*", "/api/v1/users/*/recipes")
                        .permitAll()
                        // Public recipe reading endpoints
                        .requestMatchers(HttpMethod.GET, "/api/v1/recipes/*/**")
                        .permitAll()
                        // Protected recipe mutations and listing mine
                        .requestMatchers("/api/v1/recipes", "/api/v1/recipes/**")
                        .authenticated()
                        // Protected media upload and confirmation endpoints
                        .requestMatchers("/api/v1/media/**")
                        .authenticated()
                        .anyRequest()
                        .authenticated())
                .oauth2ResourceServer(oauth2 -> oauth2.jwt(Customizer.withDefaults())
                        .authenticationEntryPoint(authenticationEntryPoint)
                        .accessDeniedHandler(accessDeniedHandler))
                .exceptionHandling(exceptions -> exceptions
                        .authenticationEntryPoint(authenticationEntryPoint)
                        .accessDeniedHandler(accessDeniedHandler))
                .addFilterAfter(rateLimitFilter, BearerTokenAuthenticationFilter.class)
                .build();
    }

    private static String escapeJson(String s) {
        if (s == null) {
            return "";
        }
        return s.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}
