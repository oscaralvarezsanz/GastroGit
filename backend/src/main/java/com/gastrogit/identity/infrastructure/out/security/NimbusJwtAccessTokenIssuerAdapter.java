package com.gastrogit.identity.infrastructure.out.security;

import com.gastrogit.identity.application.port.out.AccessTokenIssuerPort;
import com.gastrogit.identity.domain.model.User;
import com.nimbusds.jose.jwk.RSAKey;
import java.security.SecureRandom;
import java.time.Instant;
import java.util.Base64;
import org.springframework.security.oauth2.jose.jws.SignatureAlgorithm;
import org.springframework.security.oauth2.jwt.JwsHeader;
import org.springframework.security.oauth2.jwt.JwtClaimsSet;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtEncoderParameters;
import org.springframework.stereotype.Component;

@Component
public class NimbusJwtAccessTokenIssuerAdapter implements AccessTokenIssuerPort {

    private static final SecureRandom SECURE_RANDOM = new SecureRandom();

    private final JwtEncoder jwtEncoder;
    private final String keyId;

    public NimbusJwtAccessTokenIssuerAdapter(JwtEncoder jwtEncoder, RSAKey rsaKey) {
        this.jwtEncoder = jwtEncoder;
        this.keyId = rsaKey.getKeyID();
    }

    @Override
    public String issueAccessToken(User user, Instant issuedAt, Instant expiresAt) {
        JwsHeader jwsHeader =
                JwsHeader.with(SignatureAlgorithm.RS256).keyId(keyId).build();

        JwtClaimsSet claims = JwtClaimsSet.builder()
                .issuer("gastrogit")
                .subject(user.getId().toString())
                .claim("handle", user.getHandle().getValue())
                .issuedAt(issuedAt)
                .expiresAt(expiresAt)
                .build();

        return jwtEncoder.encode(JwtEncoderParameters.from(jwsHeader, claims)).getTokenValue();
    }

    @Override
    public String generateRawRefreshToken() {
        byte[] bytes = new byte[32];
        SECURE_RANDOM.nextBytes(bytes);
        return Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
    }
}
