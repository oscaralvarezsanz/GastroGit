package com.gastrogit.identity.infrastructure.out.security;

import static org.assertj.core.api.Assertions.assertThat;

import com.gastrogit.identity.domain.model.User;
import com.gastrogit.identity.domain.model.UserHandle;
import com.nimbusds.jose.jwk.JWKSet;
import com.nimbusds.jose.jwk.RSAKey;
import com.nimbusds.jose.jwk.source.ImmutableJWKSet;
import java.security.KeyPair;
import java.security.KeyPairGenerator;
import java.security.interfaces.RSAPrivateKey;
import java.security.interfaces.RSAPublicKey;
import java.time.Instant;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;
import org.springframework.security.oauth2.jwt.NimbusJwtEncoder;

class NimbusJwtAccessTokenIssuerAdapterTest {

    private NimbusJwtAccessTokenIssuerAdapter adapter;
    private JwtDecoder jwtDecoder;

    @BeforeEach
    void setUp() throws Exception {
        KeyPairGenerator keyGen = KeyPairGenerator.getInstance("RSA");
        keyGen.initialize(2048);
        KeyPair keyPair = keyGen.generateKeyPair();

        RSAKey rsaKey = new RSAKey.Builder((RSAPublicKey) keyPair.getPublic())
                .privateKey((RSAPrivateKey) keyPair.getPrivate())
                .keyID("test-key-id")
                .build();

        NimbusJwtEncoder encoder = new NimbusJwtEncoder(new ImmutableJWKSet<>(new JWKSet(rsaKey)));
        adapter = new NimbusJwtAccessTokenIssuerAdapter(encoder, rsaKey);
        jwtDecoder = NimbusJwtDecoder.withPublicKey(rsaKey.toRSAPublicKey()).build();
    }

    @Test
    @DisplayName("Generates 32-byte cryptographically random Base64URL refresh tokens")
    void generatesRawRefreshToken() {
        String token1 = adapter.generateRawRefreshToken();
        String token2 = adapter.generateRawRefreshToken();

        assertThat(token1).isNotBlank();
        assertThat(token2).isNotBlank();
        assertThat(token1).isNotEqualTo(token2);
        assertThat(token1).matches("^[a-zA-Z0-9_-]{43}$");
    }

    @Test
    @DisplayName("Issues signed RS256 JWT with subject, handle, and gastrogit issuer claims")
    void issuesValidAccessToken() {
        UUID userId = UUID.randomUUID();
        User user = new User(userId, UserHandle.of("oscar"), "Oscar", null, "hash", Instant.now());
        Instant issuedAt = Instant.now().minusSeconds(5);
        Instant expiresAt = issuedAt.plusSeconds(900);

        String jwtString = adapter.issueAccessToken(user, issuedAt, expiresAt);

        assertThat(jwtString).isNotBlank();
        assertThat(jwtString.split("\\.")).hasSize(3);

        Jwt jwt = jwtDecoder.decode(jwtString);
        assertThat(jwt.getSubject()).isEqualTo(userId.toString());
        assertThat(jwt.getClaimAsString("handle")).isEqualTo("oscar");
        assertThat(jwt.getClaimAsString("iss")).isEqualTo("gastrogit");
        assertThat(jwt.getExpiresAt()).isNotNull();
    }
}
