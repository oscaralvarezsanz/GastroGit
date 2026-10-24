package com.gastrogit.identity.application.port.out;

import com.gastrogit.identity.domain.model.User;
import com.gastrogit.identity.domain.model.UserHandle;
import java.util.Optional;
import java.util.UUID;

public interface UserRepository {

    User save(User user);

    Optional<User> findById(UUID id);

    Optional<User> findByHandle(UserHandle handle);

    boolean existsByHandle(UserHandle handle);

    void deleteById(UUID id);
}
