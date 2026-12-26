package com.gastrogit.media.application.port.in;

import com.gastrogit.media.domain.model.CacheVisibility;
import com.gastrogit.media.domain.model.SignedMediaUrl;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

public interface ResolveMediaUrlPort {

    Map<UUID, SignedMediaUrl> resolveReadableUrls(Set<UUID> mediaIds, CacheVisibility visibility);
}
