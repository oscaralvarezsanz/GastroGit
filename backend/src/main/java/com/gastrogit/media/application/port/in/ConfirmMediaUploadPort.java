package com.gastrogit.media.application.port.in;

import com.gastrogit.media.domain.model.MediaAsset;
import com.gastrogit.media.domain.model.SignedMediaUrl;
import java.util.UUID;

public interface ConfirmMediaUploadPort {

    ConfirmedMedia confirmUpload(UUID ownerUserId, UUID mediaId);

    record ConfirmedMedia(MediaAsset asset, SignedMediaUrl signedUrl) {}
}
