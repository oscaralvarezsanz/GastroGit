package com.gastrogit.identity.application.port.in;

import java.util.UUID;

public interface DeleteAccountPort {

    void deleteAccount(UUID userId);
}
