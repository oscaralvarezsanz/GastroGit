package com.gastrogit.media;

import static org.assertj.core.api.Assertions.assertThat;

import com.gastrogit.TestcontainersConfiguration;
import com.jayway.jsonpath.JsonPath;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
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
import org.springframework.test.context.TestPropertySource;

@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
@TestPropertySource(properties = "gastrogit.media.enabled=false")
@TestInstance(TestInstance.Lifecycle.PER_CLASS)
class MediaDisabledIT {

    private static final String DUMMY_SHA256 = "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef";

    @LocalServerPort
    private int port;

    @Autowired
    private JdbcClient jdbcClient;

    private final HttpClient httpClient = HttpClient.newHttpClient();
    private String accessToken;

    @BeforeAll
    void setUp() throws Exception {
        cleanDatabase();
        accessToken = registerAndGetToken("media-disabled-chef", "Disabled Chef", "DisabledSecret123!");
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
    @DisplayName("GET /api/v1/meta/client-policy returns mediaEnabled=false when media storage is disabled")
    void clientPolicyReportsMediaDisabled() throws Exception {
        HttpRequest request =
                HttpRequest.newBuilder(uri("/api/v1/meta/client-policy")).GET().build();

        HttpResponse<String> response = httpClient.send(request, HttpResponse.BodyHandlers.ofString());

        assertThat(response.statusCode()).isEqualTo(200);
        Boolean mediaEnabled = JsonPath.read(response.body(), "$.mediaEnabled");
        assertThat(mediaEnabled).isFalse();
    }

    @Test
    @DisplayName("POST /api/v1/media/uploads returns 503 MEDIA_UNAVAILABLE when media storage is disabled")
    void requestUploadReturns503WhenMediaDisabled() throws Exception {
        String body = """
                {
                    "purpose": "RECIPE_PHOTO",
                    "contentType": "image/webp",
                    "sizeBytes": 128,
                    "sha256": "%s",
                    "width": 64,
                    "height": 64
                }
                """.formatted(DUMMY_SHA256);

        HttpRequest request = HttpRequest.newBuilder(uri("/api/v1/media/uploads"))
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + accessToken)
                .header(HttpHeaders.CONTENT_TYPE, MediaType.APPLICATION_JSON_VALUE)
                .POST(HttpRequest.BodyPublishers.ofString(body))
                .build();

        HttpResponse<String> response = httpClient.send(request, HttpResponse.BodyHandlers.ofString());

        assertThat(response.statusCode()).isEqualTo(503);
        assertThat(response.headers().firstValue(HttpHeaders.CONTENT_TYPE).orElse(""))
                .contains(MediaType.APPLICATION_PROBLEM_JSON_VALUE);
        assertThat((String) JsonPath.read(response.body(), "$.errorCode")).isEqualTo("MEDIA_UNAVAILABLE");
    }

    @Test
    @DisplayName("POST /api/v1/media/{mediaId}/confirm returns 503 MEDIA_UNAVAILABLE when media storage is disabled")
    void confirmUploadReturns503WhenMediaDisabled() throws Exception {
        HttpRequest request = HttpRequest.newBuilder(uri("/api/v1/media/" + UUID.randomUUID() + "/confirm"))
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + accessToken)
                .POST(HttpRequest.BodyPublishers.noBody())
                .build();

        HttpResponse<String> response = httpClient.send(request, HttpResponse.BodyHandlers.ofString());

        assertThat(response.statusCode()).isEqualTo(503);
        assertThat(response.headers().firstValue(HttpHeaders.CONTENT_TYPE).orElse(""))
                .contains(MediaType.APPLICATION_PROBLEM_JSON_VALUE);
        assertThat((String) JsonPath.read(response.body(), "$.errorCode")).isEqualTo("MEDIA_UNAVAILABLE");
    }

    private String registerAndGetToken(String handle, String displayName, String password) throws Exception {
        String body = """
                {
                    "handle": "%s",
                    "displayName": "%s",
                    "password": "%s"
                }
                """.formatted(handle, displayName, password);

        HttpRequest request = HttpRequest.newBuilder(uri("/api/v1/auth/register"))
                .header(HttpHeaders.CONTENT_TYPE, MediaType.APPLICATION_JSON_VALUE)
                .POST(HttpRequest.BodyPublishers.ofString(body))
                .build();

        HttpResponse<String> response = httpClient.send(request, HttpResponse.BodyHandlers.ofString());
        assertThat(response.statusCode()).isEqualTo(201);
        return JsonPath.read(response.body(), "$.accessToken");
    }

    private URI uri(String path) {
        return URI.create("http://localhost:" + port + path);
    }
}
