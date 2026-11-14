package com.gastrogit.identity.application.port.in;

import com.gastrogit.identity.domain.model.User;
import java.util.List;
import java.util.UUID;

public interface ManageUserBlockPort {

    void blockUser(UUID blockerUserId, String targetHandle);

    void unblockUser(UUID blockerUserId, String targetHandle);

    List<User> listBlockedUsers(UUID blockerUserId);
}
