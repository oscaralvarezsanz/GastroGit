package com.gastrogit.media;

import static org.assertj.core.api.Assertions.assertThat;

import com.gastrogit.TestcontainersConfiguration;
import com.gastrogit.media.application.port.in.ManageMediaLifecyclePort;
import com.gastrogit.media.application.port.out.MediaStoragePort;
import com.jayway.jsonpath.JsonPath;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.time.Duration;
import java.time.Instant;
import java.util.HexFormat;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.UUID;
import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.TestInstance;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.annotation.Import;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.GenericContainer;
import org.testcontainers.containers.wait.strategy.Wait;
import org.testcontainers.utility.DockerImageName;

@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
@TestInstance(TestInstance.Lifecycle.PER_CLASS)
class MediaApiIT {

    private static final int RUSTFS_PORT = 9000;
    private static final String RUSTFS_ACCESS_KEY = "rustfsadmin";
    private static final String RUSTFS_SECRET_KEY = "rustfsadmin";
    private static final String TEST_BUCKET = "gastrogit-media-it";

    private static final GenericContainer<?> RUSTFS = new GenericContainer<>(
                    DockerImageName.parse("rustfs/rustfs:latest"))
            .withExposedPorts(RUSTFS_PORT)
            .withEnv("RUSTFS_ACCESS_KEY", RUSTFS_ACCESS_KEY)
            .withEnv("RUSTFS_SECRET_KEY", RUSTFS_SECRET_KEY)
            .withEnv("RUSTFS_ADDRESS", ":" + RUSTFS_PORT)
            .waitingFor(Wait.forListeningPort());

    static {
        RUSTFS.start();
    }

    @DynamicPropertySource
    static void registerMediaProperties(DynamicPropertyRegistry registry) {
        registry.add("gastrogit.media.enabled", () -> "true");
        registry.add(
                "gastrogit.media.s3.endpoint",
                () -> "http://" + RUSTFS.getHost() + ":" + RUSTFS.getMappedPort(RUSTFS_PORT));
        registry.add("gastrogit.media.s3.region", () -> "us-east-1");
        registry.add("gastrogit.media.s3.bucket", () -> TEST_BUCKET);
        registry.add("gastrogit.media.s3.access-key", () -> RUSTFS_ACCESS_KEY);
        registry.add("gastrogit.media.s3.secret-key", () -> RUSTFS_SECRET_KEY);
        registry.add("gastrogit.media.s3.path-style", () -> "true");
        registry.add("gastrogit.media.s3.auto-create-bucket", () -> "true");
        registry.add("gastrogit.media.cleanup.enabled", () -> "false");
    }

    @LocalServerPort
    private int port;

    @Autowired
    private JdbcClient jdbcClient;

    @Autowired
    private ManageMediaLifecyclePort manageMediaLifecyclePort;

    @Autowired
    private MediaStoragePort mediaStoragePort;

    private final HttpClient httpClient = HttpClient.newHttpClient();

    @BeforeAll
    void setUp() {
        cleanDatabase();
    }

    @AfterAll
    void tearDown() {
        cleanDatabase();
    }

    private void cleanDatabase() {
        jdbcClient
                .sql(
                        "TRUNCATE TABLE content_reports, user_blocks, commit_media_refs, media_deletion_outbox, commits, branches, repositories, refresh_tokens, users, media_assets CASCADE")
                .update();
    }

    @Test
    @DisplayName("Full upload -> dedup -> recipe/explore/My Recipes signed URLs -> photo-only commit")
    void shouldUploadConfirmAttachToRecipeAndDownloadViaSignedUrls() throws Exception {
        HttpResponse<String> policyResponse = get("/api/v1/meta/client-policy", null);
        assertThat(policyResponse.statusCode()).isEqualTo(200);
        assertThat((Boolean) JsonPath.read(policyResponse.body(), "$.mediaEnabled"))
                .isTrue();

        AuthUser chef = register("photo-chef", "Photo Chef", "PhotoSecret123!");
        byte[] coverBytes = buildValidWebp("carbonara-cover");
        String coverSha256 = sha256Hex(coverBytes);

        // Request upload grant -> 201 PENDING
        HttpResponse<String> grantResponse = requestUpload(
                chef.accessToken(), "RECIPE_PHOTO", "image/webp", coverBytes.length, coverSha256, 800, 600);
        assertThat(grantResponse.statusCode()).isEqualTo(201);
        assertThat((Boolean) JsonPath.read(grantResponse.body(), "$.alreadyExists"))
                .isFalse();
        assertThat((String) JsonPath.read(grantResponse.body(), "$.status")).isEqualTo("PENDING");
        String coverMediaId = JsonPath.read(grantResponse.body(), "$.mediaId");
        String uploadUrl = JsonPath.read(grantResponse.body(), "$.uploadUrl");
        assertThat(uploadUrl.toLowerCase(Locale.ROOT))
                .doesNotContain("x-amz-checksum-")
                .doesNotContain("x-amz-sdk-checksum-algorithm");
        Map<String, String> requiredHeaders = JsonPath.read(grantResponse.body(), "$.requiredHeaders");
        assertThat(requiredHeaders).containsEntry("Content-Type", "image/webp");
        assertThat(requiredHeaders).containsEntry("Content-Length", String.valueOf(coverBytes.length));

        // Direct HTTP PUT to RustFS via pre-signed URL
        putToPresignedUrl(uploadUrl, requiredHeaders, coverBytes);

        // Confirm upload -> 200 READY with signed URL
        HttpResponse<String> confirmResponse = confirmUpload(chef.accessToken(), coverMediaId);
        assertThat(confirmResponse.statusCode()).isEqualTo(200);
        assertThat((String) JsonPath.read(confirmResponse.body(), "$.status")).isEqualTo("READY");
        assertThat((String) JsonPath.read(confirmResponse.body(), "$.sha256")).isEqualTo(coverSha256);
        assertThat((String) JsonPath.read(confirmResponse.body(), "$.url")).isNotBlank();
        assertThat((String) JsonPath.read(confirmResponse.body(), "$.expiresAt"))
                .isNotBlank();

        // Deduplicated upload request returns 200 alreadyExists=true
        HttpResponse<String> dedupResponse = requestUpload(
                chef.accessToken(), "RECIPE_PHOTO", "image/webp", coverBytes.length, coverSha256, 800, 600);
        assertThat(dedupResponse.statusCode()).isEqualTo(200);
        assertThat((Boolean) JsonPath.read(dedupResponse.body(), "$.alreadyExists"))
                .isTrue();
        assertThat((String) JsonPath.read(dedupResponse.body(), "$.mediaId")).isEqualTo(coverMediaId);
        assertThat((String) JsonPath.read(dedupResponse.body(), "$.url")).isNotBlank();

        // Upload & confirm a step photo
        byte[] stepBytes = buildValidWebp("guanciale-step");
        String stepMediaId = uploadAndConfirm(chef.accessToken(), "RECIPE_PHOTO", stepBytes, 640, 480);

        // Create PUBLIC recipe with coverPhoto + step.photo
        String createRecipeJson =
                """
                {
                    "name": "Media Carbonara",
                    "description": "Carbonara with real R2/RustFS photos",
                    "visibility": "PUBLIC",
                    "initialCommitMessage": "Initial photo recipe",
                    "initialSnapshot": %s
                }
                """.formatted(snapshotJson(coverMediaId, "Plated carbonara", stepMediaId, "Crisp guanciale"));

        HttpResponse<String> createResponse = postJson("/api/v1/recipes", chef.accessToken(), createRecipeJson);
        assertThat(createResponse.statusCode()).isEqualTo(201);
        String slug = JsonPath.read(createResponse.body(), "$.slug");
        String rootCommitId = JsonPath.read(createResponse.body(), "$.headCommit.id");
        String rootCommitHash = JsonPath.read(createResponse.body(), "$.headCommit.commitHash");

        // GET /api/v1/recipes/{handle}/{slug}
        HttpResponse<String> recipeResponse = get("/api/v1/recipes/" + chef.handle() + "/" + slug, null);
        assertThat(recipeResponse.statusCode()).isEqualTo(200);
        String detailCoverUrl = JsonPath.read(recipeResponse.body(), "$.coverPhoto.url");
        assertThat(detailCoverUrl).isNotBlank();
        assertThat((String) JsonPath.read(recipeResponse.body(), "$.coverPhoto.sha256"))
                .isEqualTo(coverSha256);
        assertThat((String) JsonPath.read(recipeResponse.body(), "$.coverPhoto.expiresAt"))
                .isNotBlank();

        // GET /api/v1/recipes (My Recipes -> findDefaultBranchHeadCoverPhotos)
        HttpResponse<String> myRecipesResponse = get("/api/v1/recipes", chef.accessToken());
        assertThat(myRecipesResponse.statusCode()).isEqualTo(200);
        List<String> myCoverUrls =
                JsonPath.read(myRecipesResponse.body(), "$.items[?(@.slug == '" + slug + "')].coverPhoto.url");
        assertThat(myCoverUrls).hasSize(1);
        assertThat(myCoverUrls.getFirst()).isNotBlank();

        // GET /api/v1/explore/recipes (PostgresRecipeSearchRepository JSONB extraction)
        HttpResponse<String> exploreResponse = get("/api/v1/explore/recipes?q=" + slug, null);
        assertThat(exploreResponse.statusCode()).isEqualTo(200);
        List<String> exploreCoverUrls =
                JsonPath.read(exploreResponse.body(), "$.items[?(@.slug == '" + slug + "')].coverPhoto.url");
        assertThat(exploreCoverUrls).hasSize(1);
        assertThat(exploreCoverUrls.getFirst()).isNotBlank();

        // GET commit detail with cover + step signed URLs
        HttpResponse<String> commitDetailResponse =
                get("/api/v1/recipes/" + chef.handle() + "/" + slug + "/commits/" + rootCommitHash, null);
        assertThat(commitDetailResponse.statusCode()).isEqualTo(200);
        String commitCoverUrl = JsonPath.read(commitDetailResponse.body(), "$.snapshot.coverPhoto.url");
        String commitStepUrl = JsonPath.read(commitDetailResponse.body(), "$.snapshot.steps[0].photo.url");
        assertThat(commitCoverUrl).isNotBlank();
        assertThat(commitStepUrl).isNotBlank();

        // Download bytes directly from RustFS via signed GET URLs
        assertThat(downloadBytes(detailCoverUrl)).isEqualTo(coverBytes);
        assertThat(downloadBytes(exploreCoverUrls.getFirst())).isEqualTo(coverBytes);
        assertThat(downloadBytes(commitStepUrl)).isEqualTo(stepBytes);

        // Photo-only commit succeeds with a new commit hash
        byte[] replacementCoverBytes = buildValidWebp("carbonara-cover-v2");
        String replacementCoverId =
                uploadAndConfirm(chef.accessToken(), "RECIPE_PHOTO", replacementCoverBytes, 800, 600);
        String commitJson = """
                {
                    "branchName": "main",
                    "expectedHeadCommitId": "%s",
                    "message": "Update cover photo only",
                    "snapshot": %s
                }
                """.formatted(
                rootCommitId, snapshotJson(replacementCoverId, "Updated plating", stepMediaId, "Crisp guanciale"));

        HttpResponse<String> newCommitResponse =
                postJson("/api/v1/recipes/" + chef.handle() + "/" + slug + "/commits", chef.accessToken(), commitJson);
        assertThat(newCommitResponse.statusCode()).isEqualTo(201);
        String newCommitHash = JsonPath.read(newCommitResponse.body(), "$.commitHash");
        assertThat(newCommitHash).isNotEqualTo(rootCommitHash);
        String newCoverUrl = JsonPath.read(newCommitResponse.body(), "$.snapshot.coverPhoto.url");
        assertThat(downloadBytes(newCoverUrl)).isEqualTo(replacementCoverBytes);
    }

    @Test
    @DisplayName("Forged SVG declared as image/webp fails confirm with 400 INVALID_MEDIA_CONTENT and is purged")
    void shouldRejectForgedSvgUploadOnConfirmAndPurgeFromRustFs() throws Exception {
        AuthUser chef = register("svg-chef", "SVG Chef", "SvgSecret123!");
        byte[] forgedSvg = "<svg xmlns=\"http://www.w3.org/2000/svg\"></svg>".getBytes(StandardCharsets.UTF_8);

        HttpResponse<String> grantResponse = requestUpload(
                chef.accessToken(), "RECIPE_PHOTO", "image/webp", forgedSvg.length, sha256Hex(forgedSvg), 64, 64);
        assertThat(grantResponse.statusCode()).isEqualTo(201);
        String mediaId = JsonPath.read(grantResponse.body(), "$.mediaId");
        String uploadUrl = JsonPath.read(grantResponse.body(), "$.uploadUrl");
        assertThat(uploadUrl.toLowerCase(Locale.ROOT))
                .doesNotContain("x-amz-checksum-")
                .doesNotContain("x-amz-sdk-checksum-algorithm");
        Map<String, String> requiredHeaders = JsonPath.read(grantResponse.body(), "$.requiredHeaders");
        String objectKey = findObjectKey(UUID.fromString(mediaId));

        putToPresignedUrl(uploadUrl, requiredHeaders, forgedSvg);
        assertThat(mediaStoragePort.headObject(objectKey)).isPresent();

        HttpResponse<String> confirmResponse = confirmUpload(chef.accessToken(), mediaId);
        assertThat(confirmResponse.statusCode()).isEqualTo(400);
        assertThat(confirmResponse
                        .headers()
                        .firstValue(HttpHeaders.CONTENT_TYPE)
                        .orElse(""))
                .contains(MediaType.APPLICATION_PROBLEM_JSON_VALUE);
        assertThat((String) JsonPath.read(confirmResponse.body(), "$.errorCode"))
                .isEqualTo("INVALID_MEDIA_CONTENT");

        drainAndAwaitDeleted(objectKey);
        assertThat(findStatus(UUID.fromString(mediaId))).isEqualTo("DELETED");
    }

    @Test
    @DisplayName("Avatar upload, swap, block-list hydration, delete, and outbox RustFS purge")
    void shouldSwapAndDeleteAvatarAndPurgeOldObjectFromRustFs() throws Exception {
        AuthUser avatarChef = register("avatar-chef", "Avatar Chef", "AvatarSecret123!");
        AuthUser viewerChef = register("viewer-chef", "Viewer Chef", "ViewerSecret123!");

        byte[] avatar1Bytes = buildValidWebp("avatar-v1");
        byte[] avatar2Bytes = buildValidWebp("avatar-v2");
        String avatar1Id = uploadAndConfirm(avatarChef.accessToken(), "AVATAR", avatar1Bytes, 512, 512);
        String avatar2Id = uploadAndConfirm(avatarChef.accessToken(), "AVATAR", avatar2Bytes, 512, 512);
        String avatar1Key = findObjectKey(UUID.fromString(avatar1Id));
        String avatar2Key = findObjectKey(UUID.fromString(avatar2Id));

        // Set first avatar
        HttpResponse<String> set1 =
                putJson("/api/v1/users/me/avatar", avatarChef.accessToken(), "{\"mediaId\":\"" + avatar1Id + "\"}");
        assertThat(set1.statusCode()).isEqualTo(200);
        assertThat((String) JsonPath.read(set1.body(), "$.avatar.mediaId")).isEqualTo(avatar1Id);
        assertThat((String) JsonPath.read(set1.body(), "$.avatar.url")).isNotBlank();

        // Swap to second avatar
        HttpResponse<String> set2 =
                putJson("/api/v1/users/me/avatar", avatarChef.accessToken(), "{\"mediaId\":\"" + avatar2Id + "\"}");
        assertThat(set2.statusCode()).isEqualTo(200);
        assertThat((String) JsonPath.read(set2.body(), "$.avatar.mediaId")).isEqualTo(avatar2Id);

        // Public profile reflects second avatar with downloadable signed URL
        HttpResponse<String> publicProfile = get("/api/v1/users/" + avatarChef.handle(), null);
        assertThat(publicProfile.statusCode()).isEqualTo(200);
        assertThat((String) JsonPath.read(publicProfile.body(), "$.avatar.mediaId"))
                .isEqualTo(avatar2Id);
        String avatar2Url = JsonPath.read(publicProfile.body(), "$.avatar.url");
        assertThat(downloadBytes(avatar2Url)).isEqualTo(avatar2Bytes);

        // Blocked users list hydrates avatar via PostgresUserBlockRepository
        HttpResponse<String> blockResponse =
                putNoBody("/api/v1/users/me/blocks/" + avatarChef.handle(), viewerChef.accessToken());
        assertThat(blockResponse.statusCode()).isEqualTo(204);
        HttpResponse<String> blockedList = get("/api/v1/users/me/blocks", viewerChef.accessToken());
        assertThat(blockedList.statusCode()).isEqualTo(200);
        List<String> blockedAvatarIds =
                JsonPath.read(blockedList.body(), "$[?(@.handle == '" + avatarChef.handle() + "')].avatar.mediaId");
        List<String> blockedAvatarUrls =
                JsonPath.read(blockedList.body(), "$[?(@.handle == '" + avatarChef.handle() + "')].avatar.url");
        assertThat(blockedAvatarIds).containsExactly(avatar2Id);
        assertThat(blockedAvatarUrls).hasSize(1);
        assertThat(blockedAvatarUrls.getFirst()).isNotBlank();

        // Old avatar purged from RustFS while new avatar remains
        drainAndAwaitDeleted(avatar1Key);
        assertThat(mediaStoragePort.headObject(avatar2Key)).isPresent();

        // Remove avatar
        HttpResponse<String> deleteAvatar = delete("/api/v1/users/me/avatar", avatarChef.accessToken());
        assertThat(deleteAvatar.statusCode()).isEqualTo(204);

        HttpResponse<String> afterDeleteProfile = get("/api/v1/users/" + avatarChef.handle(), null);
        assertThat(afterDeleteProfile.statusCode()).isEqualTo(200);
        Object avatarField = JsonPath.read(afterDeleteProfile.body(), "$.avatar");
        assertThat(avatarField).isNull();

        drainAndAwaitDeleted(avatar2Key);
    }

    @Test
    @DisplayName("GDPR export lists media, account deletion purges RustFS & DB, and takedown serves null url")
    void shouldPurgeAllUserObjectsOnAccountDeletionAndServeNullUrlOnSurvivingReferences() throws Exception {
        // 1. Moderation takedown on a recipe photo keeps snapshot valid with null url/expiresAt
        AuthUser takedownChef = register("takedown-chef", "Takedown Chef", "TakedownSecret123!");
        byte[] takedownBytes = buildValidWebp("takedown-photo");
        String takedownMediaId = uploadAndConfirm(takedownChef.accessToken(), "RECIPE_PHOTO", takedownBytes, 640, 480);
        String takedownKey = findObjectKey(UUID.fromString(takedownMediaId));

        String takedownRecipeJson = """
                {
                    "name": "Takedown Pasta",
                    "visibility": "PUBLIC",
                    "initialCommitMessage": "Initial commit",
                    "initialSnapshot": %s
                }
                """.formatted(snapshotJson(takedownMediaId, "Photo before takedown", null, null));
        HttpResponse<String> takedownRecipeResp =
                postJson("/api/v1/recipes", takedownChef.accessToken(), takedownRecipeJson);
        assertThat(takedownRecipeResp.statusCode()).isEqualTo(201);
        String takedownSlug = JsonPath.read(takedownRecipeResp.body(), "$.slug");
        String takedownCommitHash = JsonPath.read(takedownRecipeResp.body(), "$.headCommit.commitHash");

        manageMediaLifecyclePort.takedownMedia(UUID.fromString(takedownMediaId), "TEST");
        drainAndAwaitDeleted(takedownKey);

        HttpResponse<String> recipeAfterTakedown =
                get("/api/v1/recipes/" + takedownChef.handle() + "/" + takedownSlug, null);
        assertThat(recipeAfterTakedown.statusCode()).isEqualTo(200);
        assertThat((String) JsonPath.read(recipeAfterTakedown.body(), "$.coverPhoto.mediaId"))
                .isEqualTo(takedownMediaId);
        Object takedownUrl = JsonPath.read(recipeAfterTakedown.body(), "$.coverPhoto.url");
        Object takedownExpiresAt = JsonPath.read(recipeAfterTakedown.body(), "$.coverPhoto.expiresAt");
        assertThat(takedownUrl).isNull();
        assertThat(takedownExpiresAt).isNull();

        HttpResponse<String> commitAfterTakedown = get(
                "/api/v1/recipes/" + takedownChef.handle() + "/" + takedownSlug + "/commits/" + takedownCommitHash,
                null);
        assertThat(commitAfterTakedown.statusCode()).isEqualTo(200);
        assertThat((String) JsonPath.read(commitAfterTakedown.body(), "$.snapshot.coverPhoto.mediaId"))
                .isEqualTo(takedownMediaId);
        Object commitTakedownUrl = JsonPath.read(commitAfterTakedown.body(), "$.snapshot.coverPhoto.url");
        Object commitTakedownExpiresAt = JsonPath.read(commitAfterTakedown.body(), "$.snapshot.coverPhoto.expiresAt");
        assertThat(commitTakedownUrl).isNull();
        assertThat(commitTakedownExpiresAt).isNull();

        // 2. GDPR export media list + DELETE /api/v1/users/me -> purge from RustFS & media_assets
        AuthUser deleteChef = register("delete-chef", "Delete Chef", "DeleteSecret123!");
        byte[] exportBytes = buildValidWebp("gdpr-export-photo");
        String exportSha = sha256Hex(exportBytes);
        String exportMediaId = uploadAndConfirm(deleteChef.accessToken(), "RECIPE_PHOTO", exportBytes, 800, 600);
        String exportKey = findObjectKey(UUID.fromString(exportMediaId));

        String exportRecipeJson = """
                {
                    "name": "Export Pasta",
                    "visibility": "PUBLIC",
                    "initialCommitMessage": "Initial commit",
                    "initialSnapshot": %s
                }
                """.formatted(snapshotJson(exportMediaId, "Exported photo", null, null));
        HttpResponse<String> exportRecipeResp = postJson("/api/v1/recipes", deleteChef.accessToken(), exportRecipeJson);
        assertThat(exportRecipeResp.statusCode()).isEqualTo(201);

        HttpResponse<String> exportResponse = get("/api/v1/users/me/export", deleteChef.accessToken());
        assertThat(exportResponse.statusCode()).isEqualTo(200);
        List<Map<String, Object>> mediaList = JsonPath.read(exportResponse.body(), "$.media");
        assertThat(mediaList).hasSize(1);
        assertThat((String) JsonPath.read(exportResponse.body(), "$.media[0].id"))
                .isEqualTo(exportMediaId);
        assertThat((String) JsonPath.read(exportResponse.body(), "$.media[0].purpose"))
                .isEqualTo("RECIPE_PHOTO");
        assertThat((String) JsonPath.read(exportResponse.body(), "$.media[0].contentType"))
                .isEqualTo("image/webp");
        assertThat((String) JsonPath.read(exportResponse.body(), "$.media[0].sha256"))
                .isEqualTo(exportSha);
        assertThat((String) JsonPath.read(exportResponse.body(), "$.media[0].downloadUrl"))
                .isNotBlank();
        assertThat((String) JsonPath.read(exportResponse.body(), "$.media[0].downloadUrlExpiresAt"))
                .isNotBlank();

        HttpResponse<String> deleteAccountResponse = delete("/api/v1/users/me", deleteChef.accessToken());
        assertThat(deleteAccountResponse.statusCode()).isEqualTo(204);

        drainAndAwaitDeleted(exportKey);

        Integer remainingAssets = jdbcClient
                .sql("SELECT COUNT(*) FROM media_assets WHERE owner_user_id = :ownerId OR id = :mediaId")
                .param("ownerId", deleteChef.userId())
                .param("mediaId", UUID.fromString(exportMediaId))
                .query(Integer.class)
                .single();
        assertThat(remainingAssets).isZero();
    }

    @Test
    @DisplayName("POST /api/v1/reports supports USER_PROFILE without recipeSlug")
    void shouldReportChefProfileWithoutRecipeSlug() throws Exception {
        AuthUser reporter = register("profile-reporter", "Reporter Chef", "ReportSecret123!");
        AuthUser target = register("reported-chef", "Reported Chef", "TargetSecret123!");

        String reportJson = """
                {
                    "targetType": "USER_PROFILE",
                    "ownerHandle": "%s",
                    "reason": "INAPPROPRIATE",
                    "details": "Inappropriate profile picture"
                }
                """.formatted(target.handle());

        HttpResponse<String> response = postJson("/api/v1/reports", reporter.accessToken(), reportJson);
        assertThat(response.statusCode()).isEqualTo(201);
        assertThat((String) JsonPath.read(response.body(), "$.targetType")).isEqualTo("USER_PROFILE");
        assertThat((String) JsonPath.read(response.body(), "$.ownerHandle")).isEqualTo(target.handle());
        Object reportedRecipeSlug = JsonPath.read(response.body(), "$.recipeSlug");
        assertThat(reportedRecipeSlug).isNull();
        assertThat((String) JsonPath.read(response.body(), "$.status")).isEqualTo("OPEN");
    }

    private String uploadAndConfirm(String token, String purpose, byte[] bytes, int width, int height)
            throws Exception {
        HttpResponse<String> grant =
                requestUpload(token, purpose, "image/webp", bytes.length, sha256Hex(bytes), width, height);
        assertThat(grant.statusCode()).isEqualTo(201);
        String mediaId = JsonPath.read(grant.body(), "$.mediaId");
        String uploadUrl = JsonPath.read(grant.body(), "$.uploadUrl");
        Map<String, String> requiredHeaders = JsonPath.read(grant.body(), "$.requiredHeaders");
        putToPresignedUrl(uploadUrl, requiredHeaders, bytes);
        HttpResponse<String> confirm = confirmUpload(token, mediaId);
        assertThat(confirm.statusCode()).isEqualTo(200);
        return mediaId;
    }

    private HttpResponse<String> requestUpload(
            String token, String purpose, String contentType, long sizeBytes, String sha256, int width, int height)
            throws Exception {
        String body = """
                {
                    "purpose": "%s",
                    "contentType": "%s",
                    "sizeBytes": %d,
                    "sha256": "%s",
                    "width": %d,
                    "height": %d
                }
                """.formatted(purpose, contentType, sizeBytes, sha256, width, height);
        return postJson("/api/v1/media/uploads", token, body);
    }

    private HttpResponse<String> confirmUpload(String token, String mediaId) throws Exception {
        HttpRequest request = HttpRequest.newBuilder(uri("/api/v1/media/" + mediaId + "/confirm"))
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + token)
                .POST(HttpRequest.BodyPublishers.noBody())
                .build();
        return httpClient.send(request, HttpResponse.BodyHandlers.ofString());
    }

    private void putToPresignedUrl(String uploadUrl, Map<String, String> requiredHeaders, byte[] payload)
            throws Exception {
        HttpRequest.Builder builder = HttpRequest.newBuilder(URI.create(uploadUrl));
        for (Map.Entry<String, String> entry : requiredHeaders.entrySet()) {
            // JDK HttpClient treats Content-Length as restricted and sets it automatically from BodyPublishers.
            if (!HttpHeaders.CONTENT_LENGTH.equalsIgnoreCase(entry.getKey())) {
                builder.header(entry.getKey(), entry.getValue());
            }
        }
        builder.PUT(HttpRequest.BodyPublishers.ofByteArray(payload));
        HttpResponse<Void> response = httpClient.send(builder.build(), HttpResponse.BodyHandlers.discarding());
        assertThat(response.statusCode()).isBetween(200, 299);
    }

    private byte[] downloadBytes(String signedUrl) throws Exception {
        HttpRequest request =
                HttpRequest.newBuilder(URI.create(signedUrl)).GET().build();
        HttpResponse<byte[]> response = httpClient.send(request, HttpResponse.BodyHandlers.ofByteArray());
        assertThat(response.statusCode()).isEqualTo(200);
        return response.body();
    }

    private void drainAndAwaitDeleted(String objectKey) throws InterruptedException {
        Instant deadline = Instant.now().plus(Duration.ofSeconds(5));
        while (true) {
            manageMediaLifecyclePort.drainDeletionOutbox(50);
            Integer pendingOutbox = jdbcClient
                    .sql("SELECT COUNT(*) FROM media_deletion_outbox WHERE object_key = :objectKey")
                    .param("objectKey", objectKey)
                    .query(Integer.class)
                    .single();
            if (mediaStoragePort.headObject(objectKey).isEmpty() && pendingOutbox != null && pendingOutbox == 0) {
                return;
            }
            if (Instant.now().isAfter(deadline)) {
                assertThat(mediaStoragePort.headObject(objectKey))
                        .as("Object should be deleted from RustFS: %s", objectKey)
                        .isEmpty();
                assertThat(pendingOutbox)
                        .as("Outbox row should be cleared for: %s", objectKey)
                        .isZero();
                return;
            }
            Thread.sleep(50);
        }
    }

    private String findObjectKey(UUID mediaId) {
        return jdbcClient
                .sql("SELECT object_key FROM media_assets WHERE id = :id")
                .param("id", mediaId)
                .query(String.class)
                .single();
    }

    private String findStatus(UUID mediaId) {
        return jdbcClient
                .sql("SELECT status FROM media_assets WHERE id = :id")
                .param("id", mediaId)
                .query(String.class)
                .single();
    }

    private AuthUser register(String handle, String displayName, String password) throws Exception {
        String body = """
                {
                    "handle": "%s",
                    "displayName": "%s",
                    "password": "%s"
                }
                """.formatted(handle, displayName, password);
        HttpResponse<String> response = postJson("/api/v1/auth/register", null, body);
        assertThat(response.statusCode()).isEqualTo(201);
        UUID userId = UUID.fromString(JsonPath.read(response.body(), "$.user.id"));
        String token = JsonPath.read(response.body(), "$.accessToken");
        return new AuthUser(userId, handle, token);
    }

    private HttpResponse<String> get(String path, String bearerToken) throws Exception {
        HttpRequest.Builder builder = HttpRequest.newBuilder(uri(path)).GET();
        if (bearerToken != null) {
            builder.header(HttpHeaders.AUTHORIZATION, "Bearer " + bearerToken);
        }
        return httpClient.send(builder.build(), HttpResponse.BodyHandlers.ofString());
    }

    private HttpResponse<String> postJson(String path, String bearerToken, String json) throws Exception {
        HttpRequest.Builder builder = HttpRequest.newBuilder(uri(path))
                .header(HttpHeaders.CONTENT_TYPE, MediaType.APPLICATION_JSON_VALUE)
                .POST(HttpRequest.BodyPublishers.ofString(json));
        if (bearerToken != null) {
            builder.header(HttpHeaders.AUTHORIZATION, "Bearer " + bearerToken);
        }
        return httpClient.send(builder.build(), HttpResponse.BodyHandlers.ofString());
    }

    private HttpResponse<String> putJson(String path, String bearerToken, String json) throws Exception {
        HttpRequest.Builder builder = HttpRequest.newBuilder(uri(path))
                .header(HttpHeaders.CONTENT_TYPE, MediaType.APPLICATION_JSON_VALUE)
                .PUT(HttpRequest.BodyPublishers.ofString(json));
        if (bearerToken != null) {
            builder.header(HttpHeaders.AUTHORIZATION, "Bearer " + bearerToken);
        }
        return httpClient.send(builder.build(), HttpResponse.BodyHandlers.ofString());
    }

    private HttpResponse<String> putNoBody(String path, String bearerToken) throws Exception {
        HttpRequest.Builder builder = HttpRequest.newBuilder(uri(path)).PUT(HttpRequest.BodyPublishers.noBody());
        if (bearerToken != null) {
            builder.header(HttpHeaders.AUTHORIZATION, "Bearer " + bearerToken);
        }
        return httpClient.send(builder.build(), HttpResponse.BodyHandlers.ofString());
    }

    private HttpResponse<String> delete(String path, String bearerToken) throws Exception {
        HttpRequest.Builder builder = HttpRequest.newBuilder(uri(path)).DELETE();
        if (bearerToken != null) {
            builder.header(HttpHeaders.AUTHORIZATION, "Bearer " + bearerToken);
        }
        return httpClient.send(builder.build(), HttpResponse.BodyHandlers.ofString());
    }

    private URI uri(String path) {
        return URI.create("http://localhost:" + port + path);
    }

    private static String snapshotJson(
            String coverMediaId, String coverAltText, String stepMediaId, String stepAltText) {
        String coverField = coverMediaId != null ? """
                        ,
                        "coverPhoto": {
                            "mediaId": "%s",
                            "altText": "%s"
                        }
                        """.formatted(coverMediaId, coverAltText) : "";
        String stepPhotoField = stepMediaId != null ? """
                        ,
                        "photo": {
                            "mediaId": "%s",
                            "altText": "%s"
                        }
                        """.formatted(stepMediaId, stepAltText) : "";
        return """
                {
                    "ingredients": [
                        {
                            "name": "Guanciale",
                            "slug": "guanciale",
                            "quantity": { "amount": 150, "unit": "g" },
                            "anchor": true,
                            "optional": false
                        },
                        {
                            "name": "Spaghetti",
                            "slug": "spaghetti",
                            "quantity": { "amount": 320, "unit": "g" },
                            "anchor": false,
                            "optional": false
                        }
                    ],
                    "steps": [
                        {
                            "id": "step-1",
                            "stepNumber": 1,
                            "instruction": "Crisp the guanciale slowly.",
                            "durationSeconds": 300%s
                        }
                    ],
                    "metadata": {
                        "servings": 4,
                        "prepTimeMinutes": 10,
                        "cookTimeMinutes": 15,
                        "difficulty": "MEDIUM"
                    }%s
                }
                """.formatted(stepPhotoField, coverField);
    }

    private static byte[] buildValidWebp(String marker) {
        byte[] payload = marker.getBytes(StandardCharsets.UTF_8);
        int paddedPayloadLen = payload.length + (payload.length % 2);
        int totalLength = 12 + 8 + paddedPayloadLen;
        ByteBuffer buffer = ByteBuffer.allocate(totalLength).order(ByteOrder.LITTLE_ENDIAN);
        buffer.put("RIFF".getBytes(StandardCharsets.US_ASCII));
        buffer.putInt(totalLength - 8);
        buffer.put("WEBP".getBytes(StandardCharsets.US_ASCII));
        buffer.put("VP8 ".getBytes(StandardCharsets.US_ASCII));
        buffer.putInt(payload.length);
        buffer.put(payload);
        if (payload.length % 2 != 0) {
            buffer.put((byte) 0);
        }
        return buffer.array();
    }

    private static String sha256Hex(byte[] data) {
        try {
            byte[] digest = MessageDigest.getInstance("SHA-256").digest(data);
            return HexFormat.of().formatHex(digest);
        } catch (NoSuchAlgorithmException ex) {
            throw new IllegalStateException("SHA-256 unavailable", ex);
        }
    }

    private record AuthUser(UUID userId, String handle, String accessToken) {}
}
