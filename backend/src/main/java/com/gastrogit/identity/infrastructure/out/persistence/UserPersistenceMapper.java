package com.gastrogit.identity.infrastructure.out.persistence;

import com.gastrogit.identity.domain.model.User;
import com.gastrogit.identity.domain.model.UserHandle;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;

@Mapper(componentModel = "spring")
public interface UserPersistenceMapper {

    @Mapping(target = "handle", source = "handle.value")
    UserJpaEntity toEntity(User user);

    default User toDomain(UserJpaEntity entity) {
        if (entity == null) {
            return null;
        }
        return User.builder()
                .id(entity.getId())
                .handle(UserHandle.of(entity.getHandle()))
                .displayName(entity.getDisplayName())
                .email(entity.getEmail())
                .passwordHash(entity.getPasswordHash())
                .createdAt(entity.getCreatedAt())
                .avatarMediaId(entity.getAvatarMediaId())
                .build();
    }
}
