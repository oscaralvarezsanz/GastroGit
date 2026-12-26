package com.gastrogit.media.domain.model;

import java.util.UUID;
import lombok.Builder;
import lombok.Value;

@Value
@Builder(toBuilder = true)
public class ValidatedMediaMetadata {
    UUID mediaId;
    String sha256;
    Integer width;
    Integer height;
}
