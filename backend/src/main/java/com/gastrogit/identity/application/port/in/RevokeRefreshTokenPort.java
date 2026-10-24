package com.gastrogit.identity.application.port.in;

public interface RevokeRefreshTokenPort {

    void revoke(String rawRefreshToken);
}
