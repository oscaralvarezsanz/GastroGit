package com.gastrogit.identity.infrastructure.in.web;

import com.gastrogit.api.generated.model.WebAuthResponse;
import com.gastrogit.api.generated.model.WebPublicUserProfileResponse;
import com.gastrogit.api.generated.model.WebUserProfileResponse;
import com.gastrogit.identity.domain.model.AuthTokens;
import com.gastrogit.identity.domain.model.User;
import java.time.Instant;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;

@Mapper(componentModel = "spring")
public interface IdentityWebMapper {

    @Mapping(target = "handle", source = "handle.value")
    @Mapping(target = "createdAt", source = "createdAt")
    WebUserProfileResponse toUserProfileResponse(User user);

    @Mapping(target = "handle", source = "handle.value")
    @Mapping(target = "createdAt", source = "createdAt")
    WebPublicUserProfileResponse toPublicUserProfileResponse(User user);

    @Mapping(target = "expiresIn", source = "accessTokenExpiresInSeconds")
    WebAuthResponse toAuthResponse(AuthTokens authTokens);

    default OffsetDateTime mapInstant(Instant instant) {
        return instant != null ? instant.atOffset(ZoneOffset.UTC) : null;
    }
}
