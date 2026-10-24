package com.gastrogit.identity.application.port.in;

import com.gastrogit.identity.domain.model.User;
import com.gastrogit.identity.domain.model.UserHandle;
import java.util.Collection;
import java.util.Map;
import java.util.UUID;

public interface GetUserProfilePort {

    User getById(UUID userId);

    User getByHandle(String handle);

    Map<UUID, UserHandle> findHandlesByIds(Collection<UUID> userIds);
}
