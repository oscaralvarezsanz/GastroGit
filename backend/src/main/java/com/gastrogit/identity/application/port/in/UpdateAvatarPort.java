package com.gastrogit.identity.application.port.in;

import com.gastrogit.identity.domain.model.User;
import java.util.UUID;

public interface UpdateAvatarPort {

    User updateAvatar(UUID userId, UUID mediaId);

    void removeAvatar(UUID userId);
}
