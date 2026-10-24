package com.gastrogit.identity.application.port.in;

import com.gastrogit.identity.domain.model.AuthTokens;

public interface RefreshAccessTokenPort {

    AuthTokens refresh(String rawRefreshToken);
}
