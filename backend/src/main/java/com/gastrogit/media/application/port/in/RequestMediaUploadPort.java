package com.gastrogit.media.application.port.in;

import com.gastrogit.media.domain.model.MediaPurpose;
import com.gastrogit.media.domain.model.UploadGrant;
import java.util.UUID;

public interface RequestMediaUploadPort {

    UploadGrant requestUpload(RequestUploadCommand command);

    record RequestUploadCommand(
            UUID ownerUserId,
            MediaPurpose purpose,
            String contentType,
            long sizeBytes,
            String sha256,
            Integer width,
            Integer height) {}
}
