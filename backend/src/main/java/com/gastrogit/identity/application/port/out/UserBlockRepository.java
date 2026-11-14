package com.gastrogit.identity.application.port.out;

import com.gastrogit.identity.domain.model.User;
import com.gastrogit.identity.domain.model.UserBlock;
import java.util.List;
import java.util.UUID;

public interface UserBlockRepository {

    void save(UserBlock block);

    void delete(UUID blockerUserId, UUID blockedUserId);

    List<User> findBlockedUsersByBlockerId(UUID blockerUserId);
}
