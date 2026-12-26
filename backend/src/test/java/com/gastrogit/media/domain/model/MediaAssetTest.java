package com.gastrogit.media.domain.model;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.gastrogit.media.domain.exception.InvalidMediaException;
import java.time.Instant;
import java.util.Locale;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;

class MediaAssetTest {

    private static final String VALID_SHA256 = "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef";
    private static final Instant CREATED_AT = Instant.parse("2026-12-26T18:00:00Z");

    private UUID ownerUserId;
    private UUID mediaId;

    @BeforeEach
    void setUp() {
        ownerUserId = UUID.randomUUID();
        mediaId = UUID.randomUUID();
    }

    @Test
    void shouldBuildImmutableObjectKeyFromValidatedMimeType() {
        MediaAsset avatarWebp = MediaAsset.createPending(
                mediaId, ownerUserId, MediaPurpose.AVATAR, "image/webp", 120_000L, VALID_SHA256, 512, 512, CREATED_AT);
        MediaAsset recipeJpeg = MediaAsset.createPending(
                mediaId,
                ownerUserId,
                MediaPurpose.RECIPE_PHOTO,
                "image/jpeg",
                450_000L,
                VALID_SHA256,
                1600,
                1200,
                CREATED_AT);
        MediaAsset recipePng = MediaAsset.createPending(
                mediaId,
                ownerUserId,
                MediaPurpose.RECIPE_PHOTO,
                "image/png",
                900_000L,
                VALID_SHA256,
                1024,
                768,
                CREATED_AT);

        assertThat(avatarWebp.getObjectKey()).isEqualTo("avatars/" + ownerUserId + "/" + mediaId + ".webp");
        assertThat(avatarWebp.getStatus()).isEqualTo(MediaStatus.PENDING);
        assertThat(avatarWebp.getConfirmedAt()).isNull();
        assertThat(recipeJpeg.getObjectKey()).isEqualTo("recipes/" + ownerUserId + "/" + mediaId + ".jpg");
        assertThat(recipePng.getObjectKey()).isEqualTo("recipes/" + ownerUserId + "/" + mediaId + ".png");
    }

    @ParameterizedTest
    @ValueSource(strings = {"image/svg+xml", "image/gif", "application/octet-stream", "image/webp\n", "IMAGE/JPEG", ""})
    void shouldRejectSvgAndUnknownMimeTypes(String invalidContentType) {
        assertThatThrownBy(() -> MediaAsset.createPending(
                        mediaId,
                        ownerUserId,
                        MediaPurpose.RECIPE_PHOTO,
                        invalidContentType,
                        1024L,
                        VALID_SHA256,
                        800,
                        600,
                        CREATED_AT))
                .isInstanceOf(InvalidMediaException.class);
    }

    @Test
    void shouldRejectOversizedRecipePhotoAndAvatar() {
        // Exact boundary passes
        MediaAsset maxRecipe = MediaAsset.createPending(
                mediaId,
                ownerUserId,
                MediaPurpose.RECIPE_PHOTO,
                "image/webp",
                2_097_152L,
                VALID_SHA256,
                2048,
                2048,
                CREATED_AT);
        MediaAsset maxAvatar = MediaAsset.createPending(
                mediaId,
                ownerUserId,
                MediaPurpose.AVATAR,
                "image/webp",
                524_288L,
                VALID_SHA256,
                1024,
                1024,
                CREATED_AT);
        assertThat(maxRecipe.getSizeBytes()).isEqualTo(2_097_152L);
        assertThat(maxAvatar.getSizeBytes()).isEqualTo(524_288L);

        assertThatThrownBy(() -> MediaAsset.createPending(
                        mediaId,
                        ownerUserId,
                        MediaPurpose.RECIPE_PHOTO,
                        "image/webp",
                        2_097_153L,
                        VALID_SHA256,
                        1600,
                        1200,
                        CREATED_AT))
                .isInstanceOf(InvalidMediaException.class);

        assertThatThrownBy(() -> MediaAsset.createPending(
                        mediaId,
                        ownerUserId,
                        MediaPurpose.AVATAR,
                        "image/webp",
                        524_289L,
                        VALID_SHA256,
                        512,
                        512,
                        CREATED_AT))
                .isInstanceOf(InvalidMediaException.class);

        assertThatThrownBy(() -> MediaAsset.createPending(
                        mediaId,
                        ownerUserId,
                        MediaPurpose.AVATAR,
                        "image/webp",
                        0L,
                        VALID_SHA256,
                        512,
                        512,
                        CREATED_AT))
                .isInstanceOf(InvalidMediaException.class);
    }

    @Test
    void shouldRejectOversizedDimensions() {
        assertThatThrownBy(() -> MediaAsset.createPending(
                        mediaId,
                        ownerUserId,
                        MediaPurpose.RECIPE_PHOTO,
                        "image/webp",
                        100_000L,
                        VALID_SHA256,
                        2049,
                        1000,
                        CREATED_AT))
                .isInstanceOf(InvalidMediaException.class);

        assertThatThrownBy(() -> MediaAsset.createPending(
                        mediaId,
                        ownerUserId,
                        MediaPurpose.RECIPE_PHOTO,
                        "image/webp",
                        100_000L,
                        VALID_SHA256,
                        1000,
                        2049,
                        CREATED_AT))
                .isInstanceOf(InvalidMediaException.class);

        assertThatThrownBy(() -> MediaAsset.createPending(
                        mediaId,
                        ownerUserId,
                        MediaPurpose.AVATAR,
                        "image/webp",
                        100_000L,
                        VALID_SHA256,
                        1025,
                        512,
                        CREATED_AT))
                .isInstanceOf(InvalidMediaException.class);

        assertThatThrownBy(() -> MediaAsset.createPending(
                        mediaId,
                        ownerUserId,
                        MediaPurpose.AVATAR,
                        "image/webp",
                        100_000L,
                        VALID_SHA256,
                        512,
                        1025,
                        CREATED_AT))
                .isInstanceOf(InvalidMediaException.class);
    }

    @Test
    void shouldRejectInvalidSha256WithTrailingNewlineOrUppercase() {
        assertThatThrownBy(() -> MediaAsset.createPending(
                        mediaId,
                        ownerUserId,
                        MediaPurpose.RECIPE_PHOTO,
                        "image/webp",
                        100_000L,
                        VALID_SHA256 + "\n",
                        800,
                        600,
                        CREATED_AT))
                .isInstanceOf(InvalidMediaException.class);

        assertThatThrownBy(() -> MediaAsset.createPending(
                        mediaId,
                        ownerUserId,
                        MediaPurpose.RECIPE_PHOTO,
                        "image/webp",
                        100_000L,
                        VALID_SHA256.toUpperCase(Locale.ROOT),
                        800,
                        600,
                        CREATED_AT))
                .isInstanceOf(InvalidMediaException.class);
    }

    @Test
    void shouldTransitionPendingToReadyAndRejectReadyAfterDeleted() {
        Instant confirmedAt = CREATED_AT.plusSeconds(15);
        MediaAsset pending = MediaAsset.createPending(
                mediaId,
                ownerUserId,
                MediaPurpose.RECIPE_PHOTO,
                "image/webp",
                200_000L,
                VALID_SHA256,
                null, // optional width
                null, // optional height
                CREATED_AT);

        MediaAsset ready = pending.markReady(confirmedAt);
        assertThat(ready.isReady()).isTrue();
        assertThat(ready.getConfirmedAt()).isEqualTo(confirmedAt);

        MediaAsset deleted = ready.markDeleted();
        assertThat(deleted.isDeleted()).isTrue();
        assertThatThrownBy(() -> deleted.markReady(confirmedAt.plusSeconds(5)))
                .isInstanceOf(InvalidMediaException.class);
    }
}
