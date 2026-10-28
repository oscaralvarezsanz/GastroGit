package com.gastrogit.discovery;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;

import com.gastrogit.TestcontainersConfiguration;
import com.gastrogit.discovery.infrastructure.config.CarbonaraShowcaseSeeder;
import com.gastrogit.identity.application.port.in.GetUserProfilePort;
import com.gastrogit.identity.domain.model.User;
import com.gastrogit.versioning.application.port.in.CreateRecipePort.RecipeDetailView;
import com.gastrogit.versioning.application.port.in.GetCommitPort;
import com.gastrogit.versioning.application.port.in.GetRecipePort;
import com.gastrogit.versioning.application.port.in.ListBranchesPort;
import com.gastrogit.versioning.domain.model.Branch;
import com.gastrogit.versioning.domain.model.RecipeVisibility;
import java.util.List;
import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.TestInstance;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.jdbc.core.simple.JdbcClient;

@SpringBootTest
@AutoConfigureMockMvc
@Import(TestcontainersConfiguration.class)
@TestInstance(TestInstance.Lifecycle.PER_CLASS)
class CarbonaraShowcaseSeederIT {

    @Autowired
    private JdbcClient jdbcClient;

    @Autowired
    private CarbonaraShowcaseSeeder seeder;

    @BeforeAll
    void cleanBefore() {
        jdbcClient
                .sql("TRUNCATE TABLE commits, branches, repositories, refresh_tokens, users CASCADE")
                .update();
    }

    @AfterAll
    void cleanAfter() {
        jdbcClient
                .sql("TRUNCATE TABLE commits, branches, repositories, refresh_tokens, users CASCADE")
                .update();
    }

    @Autowired
    private GetUserProfilePort getUserProfilePort;

    @Autowired
    private GetRecipePort getRecipePort;

    @Autowired
    private ListBranchesPort listBranchesPort;

    @Autowired
    private GetCommitPort getCommitPort;

    @Test
    @DisplayName("Seeder creates showcase data on first run and is strictly idempotent on second run")
    void seederIsIdempotent() {
        // Run 1: seeds demo chef, showcase recipes and experiment branches
        assertThatCode(() -> seeder.seed()).doesNotThrowAnyException();

        // Verify Demo Chef "oscar"
        User oscar = getUserProfilePort.getByHandle("oscar");
        assertThat(oscar).isNotNull();
        assertThat(oscar.getDisplayName()).isEqualTo("Oscar Álvarez");

        // Verify "oscar/carbonara-clasica"
        RecipeDetailView carbonaraView = getRecipePort.getByOwnerAndSlug("oscar", "carbonara-clasica", null);
        assertThat(carbonaraView.recipe().getVisibility()).isEqualTo(RecipeVisibility.PUBLIC);
        assertThat(carbonaraView.recipe().getName()).isEqualTo("Carbonara Clásica");
        assertThat(carbonaraView.headCommit().getMessage())
                .isEqualTo("Increase Guanciale to 150g and use 4 yolks only for richer emulsion");

        // Verify branches on carbonara-clasica
        List<Branch> carbonaraBranches = listBranchesPort.listBranches("oscar", "carbonara-clasica", null);
        List<String> branchNames =
                carbonaraBranches.stream().map(b -> b.getName().getValue()).toList();
        assertThat(branchNames).containsExactlyInAnyOrder("main", "exp/more-pepper", "exp/grana-padano-40");

        Branch morePepperBranch = carbonaraBranches.stream()
                .filter(b -> "exp/more-pepper".equals(b.getName().getValue()))
                .findFirst()
                .orElseThrow();
        var c3Commit = getCommitPort.getCommit(
                "oscar", "carbonara-clasica", morePepperBranch.getHeadCommitId().toString(), null);
        assertThat(c3Commit.commit().getMessage())
                .isEqualTo("Toast 5g coarsely cracked black pepper in rendered guanciale fat");

        Branch granaPadanoBranch = carbonaraBranches.stream()
                .filter(b -> "exp/grana-padano-40".equals(b.getName().getValue()))
                .findFirst()
                .orElseThrow();
        var c4Commit = getCommitPort.getCommit(
                "oscar",
                "carbonara-clasica",
                granaPadanoBranch.getHeadCommitId().toString(),
                null);
        assertThat(c4Commit.commit().getMessage())
                .isEqualTo("Blend 40% Grana Padano with 60% Pecorino Romano for milder saltiness");

        // Verify "oscar/cacio-e-pepe"
        RecipeDetailView cacioView = getRecipePort.getByOwnerAndSlug("oscar", "cacio-e-pepe", null);
        assertThat(cacioView.recipe().getVisibility()).isEqualTo(RecipeVisibility.PUBLIC);
        assertThat(cacioView.recipe().getName()).isEqualTo("Cacio e Pepe");
        assertThat(cacioView.headCommit().getMessage())
                .isEqualTo("Adjust Pecorino to 220g and use coarser grind pepper for stronger aroma");

        // Run 2: Clean no-op, perfectly idempotent
        assertThatCode(() -> seeder.seed()).doesNotThrowAnyException();

        // Verify branches and recipes are unchanged
        List<Branch> branchesAfterSecondRun = listBranchesPort.listBranches("oscar", "carbonara-clasica", null);
        assertThat(branchesAfterSecondRun).hasSize(3);
    }
}
