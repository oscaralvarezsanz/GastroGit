package com.gastrogit.identity.application.port.in;

import com.gastrogit.identity.domain.model.UserDataExport;
import java.util.UUID;

public interface ExportUserDataPort {

    UserDataExport exportUserData(UUID userId);
}
