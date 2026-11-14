package com.gastrogit.identity.infrastructure.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

@ConfigurationProperties(prefix = "gastrogit.security.jwt")
public record JwtProperties(
        String kid, String publicKey, String privateKey, Boolean allowEphemeralKeyGeneration, Boolean secureCookie) {

    public JwtProperties {
        if (kid == null || kid.isBlank()) {
            kid = "gastrogit-key-1";
        }
        if (allowEphemeralKeyGeneration == null) {
            allowEphemeralKeyGeneration = Boolean.TRUE;
        }
        if (secureCookie == null) {
            secureCookie = Boolean.FALSE;
        }
    }
}
