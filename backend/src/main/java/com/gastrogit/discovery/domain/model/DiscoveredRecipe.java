package com.gastrogit.discovery.domain.model;

import com.gastrogit.kitchen.domain.model.MediaRef;
import java.time.Instant;
import java.util.UUID;
import lombok.Builder;
import lombok.Value;

@Value
@Builder(toBuilder = true)
public class DiscoveredRecipe {
    UUID id;
    UUID ownerId;
    String ownerHandle;
    String ownerDisplayName;
    String name;
    String slug;
    String description;
    UUID defaultBranchId;
    MediaRef coverPhoto;
    UUID ownerAvatarMediaId;
    Instant createdAt;
}
