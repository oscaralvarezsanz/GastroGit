package com.gastrogit.versioning.domain.model;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.gastrogit.versioning.domain.exception.InvalidRecipeException;
import java.time.Instant;
import java.util.UUID;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.NullAndEmptySource;
import org.junit.jupiter.params.provider.ValueSource;

class RecipeTest {

    private static final UUID RECIPE_ID = UUID.fromString("00000000-0000-0000-0000-000000000001");
    private static final UUID OWNER_ID = UUID.fromString("00000000-0000-0000-0000-000000000002");
    private static final UUID OTHER_USER_ID = UUID.fromString("00000000-0000-0000-0000-000000000003");
    private static final UUID BRANCH_ID = UUID.fromString("00000000-0000-0000-0000-000000000004");
    private static final Instant NOW = Instant.parse("2026-10-21T18:00:00Z");

    private Recipe.RecipeBuilder defaultBuilder() {
        return Recipe.builder()
                .id(RECIPE_ID)
                .ownerId(OWNER_ID)
                .name("Carbonara Clásica")
                .visibility(RecipeVisibility.PUBLIC)
                .createdAt(NOW);
    }

    @Nested
    @DisplayName("Creation & Normalisation")
    class CreationAndNormalisation {

        @Test
        @DisplayName("Valid creation normalises name and auto-populates slug")
        void validCreationNormalisesNameAndAutoPopulatesSlug() {
            Recipe recipe =
                    defaultBuilder().name("  Carbonara   Clásica ").slug(null).build();

            assertThat(recipe.getName()).isEqualTo("Carbonara Clásica");
            assertThat(recipe.getSlug()).isEqualTo(RecipeSlug.of("carbonara-clasica"));
            assertThat(recipe.getDefaultBranchId()).isNull();
            assertThat(recipe.getForkedFromRecipeId()).isNull();
            assertThat(recipe.isFork()).isFalse();
        }

        @Test
        @DisplayName("Explicit slug and fork creation sets isFork == true")
        void explicitSlugAndForkCreation() {
            UUID originalId = UUID.randomUUID();
            Recipe recipe = defaultBuilder()
                    .name("Carbonara")
                    .slug(RecipeSlug.of("my-carbonara"))
                    .forkedFromRecipeId(originalId)
                    .build();

            assertThat(recipe.getSlug()).isEqualTo(RecipeSlug.of("my-carbonara"));
            assertThat(recipe.getForkedFromRecipeId()).isEqualTo(originalId);
            assertThat(recipe.isFork()).isTrue();
        }

        @Test
        @DisplayName("Description trimming and whitespace collapsing")
        void descriptionTrimmingAndCollapsing() {
            Recipe recipeWithDesc = defaultBuilder()
                    .description("  Una   receta tradicional de Roma  con guanciale.  ")
                    .build();
            assertThat(recipeWithDesc.getDescription()).isEqualTo("Una receta tradicional de Roma con guanciale.");

            Recipe recipeWithNullDesc = defaultBuilder().description(null).build();
            assertThat(recipeWithNullDesc.getDescription()).isNull();

            Recipe recipeWithBlankDesc =
                    defaultBuilder().description("   \t  \n  ").build();
            assertThat(recipeWithBlankDesc.getDescription()).isNull();
        }
    }

    @Nested
    @DisplayName("Visibility & Ownership Rules")
    class VisibilityAndOwnership {

        @Test
        @DisplayName("Public recipe visibility rules")
        void publicRecipeVisibility() {
            Recipe recipe = defaultBuilder().visibility(RecipeVisibility.PUBLIC).build();

            assertThat(recipe.isPublic()).isTrue();
            assertThat(recipe.isVisibleTo(OWNER_ID)).isTrue();
            assertThat(recipe.isVisibleTo(OTHER_USER_ID)).isTrue();
            assertThat(recipe.isVisibleTo(null)).isTrue();
        }

        @Test
        @DisplayName("Private recipe visibility rules")
        void privateRecipeVisibility() {
            Recipe recipe =
                    defaultBuilder().visibility(RecipeVisibility.PRIVATE).build();

            assertThat(recipe.isPublic()).isFalse();
            assertThat(recipe.isVisibleTo(OWNER_ID)).isTrue();
            assertThat(recipe.isVisibleTo(OTHER_USER_ID)).isFalse();
            assertThat(recipe.isVisibleTo(null)).isFalse();
        }

        @Test
        @DisplayName("Ownership check rules")
        void ownershipRules() {
            Recipe recipe = defaultBuilder().build();

            assertThat(recipe.isOwnedBy(OWNER_ID)).isTrue();
            assertThat(recipe.isOwnedBy(OTHER_USER_ID)).isFalse();
            assertThat(recipe.isOwnedBy(null)).isFalse();
        }
    }

    @Nested
    @DisplayName("State Transitions")
    class StateTransitions {

        @Test
        @DisplayName("withVisibility returns new Recipe leaving original unchanged")
        void withVisibilityReturnsNewRecipe() {
            Recipe original =
                    defaultBuilder().visibility(RecipeVisibility.PUBLIC).build();
            Recipe updated = original.withVisibility(RecipeVisibility.PRIVATE);

            assertThat(updated.getVisibility()).isEqualTo(RecipeVisibility.PRIVATE);
            assertThat(original.getVisibility()).isEqualTo(RecipeVisibility.PUBLIC);
        }

        @Test
        @DisplayName("withVisibility rejects null")
        void withVisibilityRejectsNull() {
            Recipe recipe = defaultBuilder().build();

            assertThatThrownBy(() -> recipe.withVisibility(null))
                    .isInstanceOf(InvalidRecipeException.class)
                    .hasMessage("Recipe visibility must not be null");
        }

        @Test
        @DisplayName("withDefaultBranchId returns new Recipe with branch set")
        void withDefaultBranchIdReturnsNewRecipe() {
            Recipe original = defaultBuilder().build();
            assertThat(original.getDefaultBranchId()).isNull();

            Recipe updated = original.withDefaultBranchId(BRANCH_ID);
            assertThat(updated.getDefaultBranchId()).isEqualTo(BRANCH_ID);
            assertThat(original.getDefaultBranchId()).isNull();
        }

        @Test
        @DisplayName("withDefaultBranchId rejects null")
        void withDefaultBranchIdRejectsNull() {
            Recipe recipe = defaultBuilder().build();

            assertThatThrownBy(() -> recipe.withDefaultBranchId(null))
                    .isInstanceOf(InvalidRecipeException.class)
                    .hasMessage("Default branch id must not be null");
        }
    }

    @Nested
    @DisplayName("Validation & Invariants")
    class ValidationAndInvariants {

        @Test
        @DisplayName("Rejects null id")
        void rejectsNullId() {
            assertThatThrownBy(() -> defaultBuilder().id(null).build())
                    .isInstanceOf(InvalidRecipeException.class)
                    .hasMessage("Recipe id must not be null");
        }

        @Test
        @DisplayName("Rejects null ownerId")
        void rejectsNullOwnerId() {
            assertThatThrownBy(() -> defaultBuilder().ownerId(null).build())
                    .isInstanceOf(InvalidRecipeException.class)
                    .hasMessage("Recipe ownerId must not be null");
        }

        @ParameterizedTest
        @NullAndEmptySource
        @ValueSource(strings = {"   ", "\t\n"})
        @DisplayName("Rejects null or blank name")
        void rejectsNullOrBlankName(String name) {
            assertThatThrownBy(() -> defaultBuilder().name(name).build())
                    .isInstanceOf(InvalidRecipeException.class)
                    .hasMessage("Recipe name must not be null or blank");
        }

        @Test
        @DisplayName("Rejects name with no alphanumeric characters")
        void rejectsNameWithNoAlphanumericCharacters() {
            assertThatThrownBy(() -> defaultBuilder().name("---").build())
                    .isInstanceOf(InvalidRecipeException.class)
                    .hasMessage("Recipe slug must contain at least one alphanumeric character");
        }

        @Test
        @DisplayName("Rejects name exceeding max length (120 chars)")
        void rejectsNameExceedingMaxLength() {
            String longName = "a".repeat(121);
            assertThatThrownBy(() -> defaultBuilder().name(longName).build())
                    .isInstanceOf(InvalidRecipeException.class)
                    .hasMessage("Recipe name must not exceed 120 characters");

            String boundaryName = "a".repeat(100) + " " + "!".repeat(19);
            Recipe recipe = defaultBuilder().name(boundaryName).build();
            assertThat(recipe.getName()).hasSize(120);
        }

        @Test
        @DisplayName("Rejects description exceeding max length (500 chars)")
        void rejectsDescriptionExceedingMaxLength() {
            String longDesc = "d".repeat(501);
            assertThatThrownBy(() -> defaultBuilder().description(longDesc).build())
                    .isInstanceOf(InvalidRecipeException.class)
                    .hasMessage("Recipe description must not exceed 500 characters");

            String boundaryDesc = "d".repeat(500);
            Recipe recipe = defaultBuilder().description(boundaryDesc).build();
            assertThat(recipe.getDescription()).hasSize(500);
        }

        @Test
        @DisplayName("Rejects null visibility")
        void rejectsNullVisibility() {
            assertThatThrownBy(() -> defaultBuilder().visibility(null).build())
                    .isInstanceOf(InvalidRecipeException.class)
                    .hasMessage("Recipe visibility must not be null");
        }

        @Test
        @DisplayName("Rejects null createdAt")
        void rejectsNullCreatedAt() {
            assertThatThrownBy(() -> defaultBuilder().createdAt(null).build())
                    .isInstanceOf(InvalidRecipeException.class)
                    .hasMessage("Recipe createdAt must not be null");
        }

        @Test
        @DisplayName("Rejects recipe forked from itself")
        void rejectsRecipeForkedFromItself() {
            assertThatThrownBy(
                            () -> defaultBuilder().forkedFromRecipeId(RECIPE_ID).build())
                    .isInstanceOf(InvalidRecipeException.class)
                    .hasMessage("Recipe cannot be forked from itself");
        }
    }
}
