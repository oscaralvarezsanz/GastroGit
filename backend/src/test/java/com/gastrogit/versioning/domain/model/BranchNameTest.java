package com.gastrogit.versioning.domain.model;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.gastrogit.versioning.domain.exception.InvalidBranchException;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.NullAndEmptySource;
import org.junit.jupiter.params.provider.ValueSource;

class BranchNameTest {

    @Nested
    @DisplayName("Valid Creation & Normalisation")
    class ValidCreationTests {

        @ParameterizedTest
        @ValueSource(
                strings = {
                    "main",
                    "exp/more-pepper",
                    "exp/lactose-free",
                    "feature/v2/crispy-guanciale",
                    "develop",
                    "v1",
                    "recipe-1/step-2"
                })
        @DisplayName("Accepts valid branch names")
        void acceptsValidBranchNames(String name) {
            BranchName branchName = BranchName.of(name);
            assertThat(branchName.getValue()).isEqualTo(name);
        }

        @Test
        @DisplayName("Normalises surrounding whitespace and uppercase")
        void normalisesSurroundingWhitespaceAndUppercase() {
            BranchName branchName = BranchName.of("  EXP/More-Pepper ");
            assertThat(branchName.getValue()).isEqualTo("exp/more-pepper");
        }

        @Test
        @DisplayName("Supports builder and toBuilder")
        void supportsBuilderAndToBuilder() {
            BranchName branchName = BranchName.builder().value("feature/test").build();
            assertThat(branchName.getValue()).isEqualTo("feature/test");

            BranchName updated = branchName.toBuilder().value("feature/updated").build();
            assertThat(updated.getValue()).isEqualTo("feature/updated");
        }

        @Test
        @DisplayName("Accepts exactly 50 characters")
        void acceptsExactly50Characters() {
            String name50 = "a".repeat(50);
            BranchName branchName = BranchName.of(name50);
            assertThat(branchName.getValue()).isEqualTo(name50);
        }
    }

    @Nested
    @DisplayName("MAIN Constant")
    class MainConstantTests {

        @Test
        @DisplayName("BranchName.MAIN equals BranchName.of('main')")
        void mainConstantEqualsOfMain() {
            BranchName mainFromFactory = BranchName.of("main");
            assertThat(BranchName.MAIN).isEqualTo(mainFromFactory);
            assertThat(BranchName.MAIN.hashCode()).isEqualTo(mainFromFactory.hashCode());
            assertThat(BranchName.MAIN.getValue()).isEqualTo("main");
        }
    }

    @Nested
    @DisplayName("Invariant Violations")
    class InvariantViolationTests {

        @ParameterizedTest
        @NullAndEmptySource
        @ValueSource(strings = {"   ", "\t", "\n"})
        @DisplayName("Rejects null or blank values")
        void rejectsNullOrBlankValues(String invalid) {
            assertThatThrownBy(() -> BranchName.of(invalid))
                    .isInstanceOf(InvalidBranchException.class)
                    .hasMessage("Branch name must not be null or blank");
        }

        @ParameterizedTest
        @ValueSource(strings = {"head", "HEAD", "Head", "  hEaD  "})
        @DisplayName("Rejects reserved branch name 'head'")
        void rejectsReservedHead(String head) {
            assertThatThrownBy(() -> BranchName.of(head))
                    .isInstanceOf(InvalidBranchException.class)
                    .hasMessage("Branch name 'head' is reserved");
        }

        @ParameterizedTest
        @ValueSource(
                strings = {
                    "/main",
                    "main/",
                    "-main",
                    "main-",
                    "exp//pepper",
                    "exp--pepper",
                    "exp/-pepper",
                    "exp/pepper-",
                    "exp_pepper",
                    "exp pepper",
                    "exp.pepper",
                    "exp@pepper",
                    "main!",
                    "exp/more--pepper",
                    "/",
                    "-",
                    "a/b/c/",
                    "/a/b/c"
                })
        @DisplayName("Rejects invalid format")
        void rejectsInvalidFormat(String invalid) {
            assertThatThrownBy(() -> BranchName.of(invalid))
                    .isInstanceOf(InvalidBranchException.class)
                    .hasMessageStartingWith("Invalid branch name format:");
        }

        @Test
        @DisplayName("Rejects branch names exceeding 50 characters")
        void rejectsExceeding50Characters() {
            String name51 = "a".repeat(51);
            assertThatThrownBy(() -> BranchName.of(name51))
                    .isInstanceOf(InvalidBranchException.class)
                    .hasMessage("Branch name must not exceed 50 characters");
        }
    }
}
