package com.gastrogit.identity.application.port.in;

import com.gastrogit.identity.domain.model.AuthTokens;

public interface RegisterUserPort {

    AuthTokens register(RegisterCommand command);

    record RegisterCommand(String handle, String displayName, String rawPassword) {}
}
