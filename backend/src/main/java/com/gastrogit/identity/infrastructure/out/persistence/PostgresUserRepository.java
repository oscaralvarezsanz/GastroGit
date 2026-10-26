package com.gastrogit.identity.infrastructure.out.persistence;

import com.gastrogit.identity.application.port.out.UserRepository;
import com.gastrogit.identity.domain.exception.DuplicateHandleException;
import com.gastrogit.identity.domain.model.User;
import com.gastrogit.identity.domain.model.UserHandle;
import java.util.Optional;
import java.util.UUID;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.stereotype.Repository;

@Repository
public class PostgresUserRepository implements UserRepository {

    private static final Logger log = LoggerFactory.getLogger(PostgresUserRepository.class);

    private final UserSpringDataRepository userSpringDataRepository;
    private final UserPersistenceMapper userPersistenceMapper;

    public PostgresUserRepository(
            UserSpringDataRepository userSpringDataRepository, UserPersistenceMapper userPersistenceMapper) {
        this.userSpringDataRepository = userSpringDataRepository;
        this.userPersistenceMapper = userPersistenceMapper;
    }

    @Override
    public User save(User user) {
        UserJpaEntity entity = userPersistenceMapper.toEntity(user);
        try {
            UserJpaEntity saved = userSpringDataRepository.saveAndFlush(entity);
            return userPersistenceMapper.toDomain(saved);
        } catch (DataIntegrityViolationException ex) {
            String message = ex.getMessage();
            if (message != null && (message.contains("uq_users_handle") || message.contains("users_handle_key"))) {
                log.warn(
                        "Failed to save user: duplicate handle '{}' (userId={})",
                        user.getHandle().getValue(),
                        user.getId(),
                        ex);
                throw new DuplicateHandleException(
                        "User handle already in use: " + user.getHandle().getValue(), ex);
            }
            log.error(
                    "Failed to save user due to data integrity violation (userId={}, handle='{}')",
                    user.getId(),
                    user.getHandle().getValue(),
                    ex);
            throw ex;
        }
    }

    @Override
    public Optional<User> findById(UUID id) {
        return userSpringDataRepository.findById(id).map(userPersistenceMapper::toDomain);
    }

    @Override
    public Optional<User> findByHandle(UserHandle handle) {
        return userSpringDataRepository.findByHandle(handle.getValue()).map(userPersistenceMapper::toDomain);
    }

    @Override
    public boolean existsByHandle(UserHandle handle) {
        return userSpringDataRepository.existsByHandle(handle.getValue());
    }

    @Override
    public void deleteById(UUID id) {
        try {
            userSpringDataRepository.deleteById(id);
        } catch (Exception ex) {
            log.error("Failed to delete user with id {}", id, ex);
            throw ex;
        }
    }
}
