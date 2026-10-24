package com.gastrogit.identity.application.port.out;

import com.gastrogit.identity.domain.model.User;
import java.time.Instant;

public interface AccessTokenIssuerPort {

    String issueAccessToken(User user, Instant issuedAt, Instant expiresAt);

    String generateRawRefreshToken();
}
