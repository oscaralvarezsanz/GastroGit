package com.gastrogit.versioning;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.gastrogit.TestcontainersConfiguration;
import com.gastrogit.discovery.infrastructure.config.CarbonaraShowcaseSeeder;
import com.jayway.jsonpath.JsonPath;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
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
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

@SpringBootTest
@AutoConfigureMockMvc
@Import(TestcontainersConfiguration.class)
@TestInstance(TestInstance.Lifecycle.PER_CLASS)
class PerformanceBenchmarkIT {

    private static final int TOTAL_COMMITS = 1_000;
    private static final int MEASURED_RUNS = 30;
    private static final double P95_BUDGET_MS = 200.0;

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private CarbonaraShowcaseSeeder seeder;

    @Autowired
    private JdbcTemplate jdbcTemplate;

    private String benchmarkSlug;

    @BeforeAll
    void setUp() throws Exception {
        cleanDatabase();
        seeder.seed();

        String oscarToken = login("oscar", "CarbonaraSecret123!");
        String createRecipeBody = """
                {
                    "name": "1000-Commit Carbonara Benchmark",
                    "description": "Large history DAG benchmark recipe",
                    "visibility": "PUBLIC",
                    "initialCommitMessage": "Commit 1",
                    "initialSnapshot": {
                        "ingredients": [
                            {
                                "name": "Guanciale",
                                "slug": "guanciale",
                                "quantity": {"amount": 150, "unit": "g"},
                                "anchor": true,
                                "optional": false
                            }
                        ],
                        "steps": [
                            {
                                "id": "step-1",
                                "stepNumber": 1,
                                "instruction": "Crisp guanciale.",
                                "durationSeconds": 300
                            }
                        ],
                        "metadata": {
                            "servings": 4,
                            "prepTimeMinutes": 10,
                            "cookTimeMinutes": 15,
                            "difficulty": "MEDIUM"
                        }
                    }
                }
                """;
        MvcResult recipeResult = mockMvc.perform(post("/api/v1/recipes")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + oscarToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(createRecipeBody))
                .andExpect(status().isCreated())
                .andReturn();
        String recipeJson = recipeResult.getResponse().getContentAsString();
        benchmarkSlug = JsonPath.read(recipeJson, "$.slug");
        UUID repoId = UUID.fromString(JsonPath.read(recipeJson, "$.id"));
        UUID rootCommitId = UUID.fromString(JsonPath.read(recipeJson, "$.headCommit.id"));

        UUID authorId =
                jdbcTemplate.queryForObject("SELECT author_id FROM commits WHERE id = ?", UUID.class, rootCommitId);
        String rootTreePath = jdbcTemplate.queryForObject(
                "SELECT tree_path::text FROM commits WHERE id = ?", String.class, rootCommitId);
        String snapshotJson = jdbcTemplate.queryForObject(
                "SELECT snapshot::text FROM commits WHERE id = ?", String.class, rootCommitId);

        // Batch-insert 999 additional commits across 20 branches of 50 commits (1,000 commits total,
        // keeping ltree depth <= 51 so PostgreSQL GiST index insertion stays well within max_stack_depth).
        Instant baseTime = Instant.now().minusSeconds(TOTAL_COMMITS);
        List<Object[]> batchArgs = new ArrayList<>(TOTAL_COMMITS - 1);
        final int branchDepth = 50;
        UUID mainHeadId = rootCommitId;
        UUID branchPointId = rootCommitId;
        UUID parentId = rootCommitId;
        String currentPath = rootTreePath;

        for (int i = 2; i <= TOTAL_COMMITS; i++) {
            if ((i - 1) % branchDepth == 0) {
                parentId = rootCommitId;
                currentPath = rootTreePath;
            }
            UUID commitId = UUID.randomUUID();
            String label = "c" + i;
            currentPath = currentPath + "." + label;
            String commitHash = String.format("%064x", i);
            batchArgs.add(new Object[] {
                commitId,
                repoId,
                authorId,
                parentId,
                commitHash,
                "Benchmark commit " + i,
                currentPath,
                snapshotJson,
                Timestamp.from(baseTime.plusSeconds(i))
            });
            if (i == branchDepth) {
                mainHeadId = commitId;
            }
            if (i == 25) {
                branchPointId = commitId;
            }
            parentId = commitId;
        }

        jdbcTemplate.batchUpdate("""
                INSERT INTO commits (id, repo_id, author_id, parent_id, commit_hash, message, tree_path, snapshot, created_at)
                VALUES (?, ?, ?, ?, ?, ?, CAST(? AS ltree), CAST(? AS jsonb), ?)
                """, batchArgs);

        // Advance main branch head and add a secondary branch
        jdbcTemplate.update(
                "UPDATE branches SET head_commit_id = ? WHERE repo_id = ? AND name = 'main'", mainHeadId, repoId);
        jdbcTemplate.update(
                "INSERT INTO branches (id, repo_id, name, head_commit_id, created_at) VALUES (?, ?, ?, ?, ?)",
                UUID.randomUUID(),
                repoId,
                "experiment-v2",
                branchPointId,
                Timestamp.from(Instant.now()));
    }

    @AfterAll
    void tearDown() {
        cleanDatabase();
    }

    private void cleanDatabase() {
        jdbcTemplate.execute(
                "TRUNCATE TABLE content_reports, user_blocks, commits, branches, repositories, refresh_tokens, users CASCADE");
    }

    private String login(String handle, String password) throws Exception {
        String body = """
                {
                    "handle": "%s",
                    "password": "%s"
                }
                """.formatted(handle, password);
        MvcResult result = mockMvc.perform(post("/api/v1/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isOk())
                .andReturn();
        return JsonPath.read(result.getResponse().getContentAsString(), "$.accessToken");
    }

    @Test
    @DisplayName("p95 latency < 200 ms for 1,000-commit history, recipe detail, and explore search")
    void readEndpointsMeetP95LatencyBudget() throws Exception {
        String historyUrl = "/api/v1/recipes/oscar/" + benchmarkSlug + "/history?limit=50";
        String detailUrl = "/api/v1/recipes/oscar/" + benchmarkSlug;
        String exploreUrl = "/api/v1/explore/recipes?q=carbonara";

        // Warmup
        for (int i = 0; i < 3; i++) {
            mockMvc.perform(get(historyUrl)).andExpect(status().isOk());
            mockMvc.perform(get(detailUrl)).andExpect(status().isOk());
            mockMvc.perform(get(exploreUrl)).andExpect(status().isOk());
        }

        double historyP95 = measureP95Millis(historyUrl);
        double detailP95 = measureP95Millis(detailUrl);
        double exploreP95 = measureP95Millis(exploreUrl);

        assertThat(historyP95).as("history p95 (ms)").isLessThan(P95_BUDGET_MS);
        assertThat(detailP95).as("recipe detail p95 (ms)").isLessThan(P95_BUDGET_MS);
        assertThat(exploreP95).as("explore search p95 (ms)").isLessThan(P95_BUDGET_MS);
    }

    private double measureP95Millis(String url) throws Exception {
        List<Double> latenciesMs = new ArrayList<>(MEASURED_RUNS);
        for (int i = 0; i < MEASURED_RUNS; i++) {
            long startNanos = System.nanoTime();
            mockMvc.perform(get(url)).andExpect(status().isOk());
            long elapsedNanos = System.nanoTime() - startNanos;
            latenciesMs.add(elapsedNanos / 1_000_000.0);
        }
        Collections.sort(latenciesMs);
        int p95Index = Math.min(latenciesMs.size() - 1, (int) Math.ceil(0.95 * latenciesMs.size()) - 1);
        return latenciesMs.get(p95Index);
    }
}
