package com.gastrogit;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.gastrogit.discovery.infrastructure.config.CarbonaraShowcaseSeeder;
import com.gastrogit.identity.infrastructure.config.RequestCorrelationFilter;
import com.jayway.jsonpath.JsonPath;
import io.micrometer.core.instrument.MeterRegistry;
import io.micrometer.registry.otlp.OtlpMeterRegistry;
import java.util.UUID;
import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.TestInstance;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

@SpringBootTest
@AutoConfigureMockMvc
@Import(TestcontainersConfiguration.class)
@TestInstance(TestInstance.Lifecycle.PER_CLASS)
class ObservabilityAndMetricsIT {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private MeterRegistry meterRegistry;

    @Autowired
    private CarbonaraShowcaseSeeder seeder;

    @Autowired
    private JdbcClient jdbcClient;

    @BeforeAll
    void setUp() {
        cleanDatabase();
        seeder.seed();
    }

    @AfterAll
    void tearDown() {
        cleanDatabase();
    }

    private void cleanDatabase() {
        jdbcClient
                .sql(
                        "TRUNCATE TABLE content_reports, user_blocks, commits, branches, repositories, refresh_tokens, users CASCADE")
                .update();
    }

    @Test
    @DisplayName("1. Request correlation echoes valid X-Request-Id and generates UUID when absent")
    void requestCorrelationHeaderPropagatesOrGeneratesUuid() throws Exception {
        mockMvc.perform(get("/api/v1/meta/client-policy").header(RequestCorrelationFilter.HEADER_NAME, "test-req-123"))
                .andExpect(status().isOk())
                .andExpect(header().string(RequestCorrelationFilter.HEADER_NAME, "test-req-123"));

        MvcResult result = mockMvc.perform(get("/api/v1/meta/client-policy"))
                .andExpect(status().isOk())
                .andExpect(header().exists(RequestCorrelationFilter.HEADER_NAME))
                .andReturn();

        String generatedId = result.getResponse().getHeader(RequestCorrelationFilter.HEADER_NAME);
        assertThat(UUID.fromString(generatedId)).isNotNull();
    }

    @Test
    @DisplayName("2. OpenTelemetry OtlpMeterRegistry is on classpath and custom domain meters record events")
    void customDomainMetersRecordEvents() throws Exception {
        assertThat(OtlpMeterRegistry.class).isNotNull();

        // Register a new user
        String registerBody = """
                {
                    "handle": "otel-chef",
                    "displayName": "OTel Chef",
                    "password": "OtelPassword123!"
                }
                """;
        mockMvc.perform(post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(registerBody))
                .andExpect(status().isCreated());

        // Login success & failure
        String loginBody = """
                {
                    "handle": "otel-chef",
                    "password": "OtelPassword123!"
                }
                """;
        MvcResult loginResult = mockMvc.perform(post("/api/v1/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(loginBody))
                .andExpect(status().isOk())
                .andReturn();
        String accessToken = JsonPath.read(loginResult.getResponse().getContentAsString(), "$.accessToken");

        mockMvc.perform(post("/api/v1/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"handle\":\"otel-chef\",\"password\":\"WrongPass123!\"}"))
                .andExpect(status().isUnauthorized());

        // Create recipe
        String createRecipeBody = """
                {
                    "name": "Observability Soup",
                    "description": "Instrumented broth",
                    "visibility": "PUBLIC",
                    "initialCommitMessage": "Initial recipe",
                    "initialSnapshot": {
                        "ingredients": [
                            {
                                "name": "Water",
                                "slug": "water",
                                "quantity": {"amount": 500, "unit": "ml"},
                                "anchor": true,
                                "optional": false
                            }
                        ],
                        "steps": [
                            {
                                "id": "step-1",
                                "stepNumber": 1,
                                "instruction": "Boil water.",
                                "durationSeconds": 300
                            }
                        ],
                        "metadata": {
                            "servings": 2,
                            "prepTimeMinutes": 5,
                            "cookTimeMinutes": 10,
                            "difficulty": "EASY"
                        }
                    }
                }
                """;
        MvcResult recipeResult = mockMvc.perform(post("/api/v1/recipes")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + accessToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(createRecipeBody))
                .andExpect(status().isCreated())
                .andReturn();
        String recipeJson = recipeResult.getResponse().getContentAsString();
        String slug = JsonPath.read(recipeJson, "$.slug");
        String headCommitId = JsonPath.read(recipeJson, "$.headCommit.id");

        // Create commit
        String commitBody = """
                {
                    "message": "Add salt",
                    "expectedHeadCommitId": "%s",
                    "snapshot": {
                        "ingredients": [
                            {
                                "name": "Water",
                                "slug": "water",
                                "quantity": {"amount": 500, "unit": "ml"},
                                "anchor": true,
                                "optional": false
                            },
                            {
                                "name": "Salt",
                                "slug": "salt",
                                "quantity": {"amount": 5, "unit": "g"},
                                "anchor": false,
                                "optional": false
                            }
                        ],
                        "steps": [
                            {
                                "id": "step-1",
                                "stepNumber": 1,
                                "instruction": "Boil salted water.",
                                "durationSeconds": 300
                            }
                        ],
                        "metadata": {
                            "servings": 2,
                            "prepTimeMinutes": 5,
                            "cookTimeMinutes": 10,
                            "difficulty": "EASY"
                        }
                    }
                }
                """.formatted(headCommitId);
        mockMvc.perform(post("/api/v1/recipes/otel-chef/" + slug + "/commits")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + accessToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(commitBody))
                .andExpect(status().isCreated());

        // Trigger non-fast-forward conflict using stale headCommitId
        mockMvc.perform(post("/api/v1/recipes/otel-chef/" + slug + "/commits")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + accessToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(commitBody))
                .andExpect(status().isConflict());

        // Create content report
        String reportBody = """
                {
                    "ownerHandle": "oscar",
                    "recipeSlug": "carbonara-clasica",
                    "reason": "SPAM",
                    "details": "Test report for metrics"
                }
                """;
        mockMvc.perform(post("/api/v1/reports")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + accessToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(reportBody))
                .andExpect(status().isCreated());

        // Query history
        mockMvc.perform(get("/api/v1/recipes/otel-chef/" + slug + "/history")).andExpect(status().isOk());

        assertThat(meterRegistry.counter("gastrogit.auth.registrations").count())
                .isGreaterThanOrEqualTo(1.0);
        assertThat(meterRegistry
                        .counter("gastrogit.auth.logins", "outcome", "success")
                        .count())
                .isGreaterThanOrEqualTo(1.0);
        assertThat(meterRegistry
                        .counter("gastrogit.auth.logins", "outcome", "failure")
                        .count())
                .isGreaterThanOrEqualTo(1.0);
        assertThat(meterRegistry
                        .counter("gastrogit.recipes.created", "visibility", "PUBLIC")
                        .count())
                .isGreaterThanOrEqualTo(1.0);
        assertThat(meterRegistry.counter("gastrogit.commits.created").count()).isGreaterThanOrEqualTo(1.0);
        assertThat(meterRegistry.counter("gastrogit.commits.non_fast_forward").count())
                .isGreaterThanOrEqualTo(1.0);
        assertThat(meterRegistry
                        .counter("gastrogit.moderation.reports", "reason", "SPAM")
                        .count())
                .isGreaterThanOrEqualTo(1.0);
        assertThat(meterRegistry
                        .timer("gastrogit.history.traversal.duration", "firstParentOnly", "false")
                        .count())
                .isGreaterThanOrEqualTo(1L);
    }
}
