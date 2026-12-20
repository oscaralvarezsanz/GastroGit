package com.gastrogit.identity.infrastructure.config;

import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.boot.context.properties.bind.ConstructorBinding;

@ConfigurationProperties(prefix = "gastrogit.security.jwt")
public record JwtProperties(
        String kid,
        String publicKey,
        String privateKey,
        Boolean allowEphemeralKeyGeneration,
        Boolean secureCookie,
        String cookieSameSite) {

    public JwtProperties(
            String kid,
            String publicKey,
            String privateKey,
            Boolean allowEphemeralKeyGeneration,
            Boolean secureCookie) {
        this(kid, publicKey, privateKey, allowEphemeralKeyGeneration, secureCookie, "Strict");
    }

    @ConstructorBinding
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
        if (cookieSameSite == null || cookieSameSite.isBlank()) {
            cookieSameSite = "Strict";
        }
    }
}
