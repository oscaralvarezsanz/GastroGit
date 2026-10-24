package com.gastrogit.identity.application.port.in;

import com.gastrogit.identity.domain.model.AuthTokens;

public interface AuthenticateUserPort {

    AuthTokens authenticate(LoginCommand command);

    record LoginCommand(String handle, String rawPassword) {}
}
