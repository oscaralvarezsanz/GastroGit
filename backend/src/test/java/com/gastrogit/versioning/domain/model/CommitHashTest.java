package com.gastrogit.versioning.domain.model;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.gastrogit.kitchen.domain.model.CookingMetadata;
import com.gastrogit.kitchen.domain.model.CookingStep;
import com.gastrogit.kitchen.domain.model.Difficulty;
import com.gastrogit.kitchen.domain.model.Quantity;
import com.gastrogit.kitchen.domain.model.RecipeIngredient;
import com.gastrogit.kitchen.domain.model.RecipeSnapshot;
import com.gastrogit.kitchen.domain.model.StepId;
import com.gastrogit.kitchen.domain.model.Unit;
import com.gastrogit.versioning.domain.exception.InvalidCommitException;
import java.util.List;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.NullAndEmptySource;
import org.junit.jupiter.params.provider.ValueSource;

class CommitHashTest {

    private static final String VALID_HEX = "a1b2c3d4e5f67890123456789abcdef0123456789abcdef0123456789abcdef0";
    private static final String UPPER_HEX = "A1B2C3D4E5F67890123456789ABCDEF0123456789ABCDEF0123456789ABCDEF0";

    private RecipeSnapshot sampleSnapshot;

    @BeforeEach
    void setUp() {
        RecipeIngredient spaghetti = RecipeIngredient.builder()
                .name("Spaghetti")
                .quantity(Quantity.of(320, Unit.GRAM))
                .anchor(true)
                .build();
        CookingStep step = CookingStep.builder()
                .id(StepId.of("boil-pasta"))
                .stepNumber(1)
                .instruction("Boil pasta in salted water")
                .build();
        CookingMetadata metadata = CookingMetadata.builder()
                .servings(4)
                .prepTimeMinutes(10)
                .cookTimeMinutes(15)
                .difficulty(Difficulty.EASY)
                .build();
        sampleSnapshot = RecipeSnapshot.builder()
                .ingredients(List.of(spaghetti))
                .steps(List.of(step))
                .metadata(metadata)
                .build();
    }

    @Nested
    @DisplayName("Valid Creation & Normalisation")
    class ValidCreationAndNormalisation {

        @Test
        @DisplayName("Accepts valid 64-char lowercase hex and returns 8-char shortHash")
        void acceptsValid64CharHex() {
            CommitHash hash = CommitHash.of(VALID_HEX);

            assertThat(hash.getValue()).isEqualTo(VALID_HEX);
            assertThat(hash.shortHash()).isEqualTo(VALID_HEX.substring(0, 8));
            assertThat(hash.shortHash()).isEqualTo("a1b2c3d4");
        }

        @Test
        @DisplayName("Normalises uppercase hex to lowercase and trims surrounding whitespace")
        void normalisesUppercaseAndTrimsWhitespace() {
            CommitHash hash = CommitHash.of("   " + UPPER_HEX + "   ");

            assertThat(hash.getValue()).isEqualTo(VALID_HEX);
            assertThat(hash.shortHash()).isEqualTo("a1b2c3d4");
        }

        @Test
        @DisplayName("Builder pattern and toBuilder work as expected")
        void builderPatternWorks() {
            CommitHash hash = CommitHash.builder().value(VALID_HEX).build();
            CommitHash copied = hash.toBuilder().build();

            assertThat(hash).isEqualTo(copied);
            assertThat(hash.hashCode()).isEqualTo(copied.hashCode());
        }
    }

    @Nested
    @DisplayName("Invariant Violations")
    class InvariantViolations {

        @ParameterizedTest
        @NullAndEmptySource
        @ValueSource(strings = {" ", "\t", "\n"})
        @DisplayName("Rejects null or blank commit hash")
        void rejectsNullOrBlank(String value) {
            assertThatThrownBy(() -> CommitHash.of(value))
                    .isInstanceOf(InvalidCommitException.class)
                    .hasMessage("CommitHash must not be null or blank");
        }

        @ParameterizedTest
        @ValueSource(
                strings = {
                    "a1b2c3d4e5f67890", // too short (16 chars)
                    "a1b2c3d4e5f67890123456789abcdef0123456789abcdef0123456789abcdef", // 63 chars
                    "a1b2c3d4e5f67890123456789abcdef0123456789abcdef0123456789abcdef00", // 65 chars
                    "g1b2c3d4e5f67890123456789abcdef0123456789abcdef0123456789abcdef0", // invalid char 'g'
                    "z1b2c3d4e5f67890123456789abcdef0123456789abcdef0123456789abcdef0", // invalid char 'z'
                    "a1b2c3d4e5f67890123456789abcdef0123456789abcdef0123456789abcde-" // non-hex '-'
                })
        @DisplayName("Rejects invalid length or non-hex string")
        void rejectsInvalidLengthOrNonHex(String value) {
            assertThatThrownBy(() -> CommitHash.of(value))
                    .isInstanceOf(InvalidCommitException.class)
                    .hasMessageStartingWith("CommitHash must be a 64-character hexadecimal SHA-256 string");
        }
    }

    @Nested
    @DisplayName("Merkle DAG SHA-256 Calculation")
    class MerkleCalculation {

        @Test
        @DisplayName("Throws exception if snapshot is null")
        void throwsWhenSnapshotIsNull() {
            assertThatThrownBy(() -> CommitHash.calculate(null, null, null))
                    .isInstanceOf(InvalidCommitException.class)
                    .hasMessage("Snapshot must not be null when calculating CommitHash");
        }

        @Test
        @DisplayName("Throws exception if mergeParentHash is present without parentHash")
        void throwsWhenMergeParentPresentWithoutParent() {
            CommitHash mergeParent = CommitHash.of(VALID_HEX);

            assertThatThrownBy(() -> CommitHash.calculate(sampleSnapshot, null, mergeParent))
                    .isInstanceOf(InvalidCommitException.class)
                    .hasMessage("Cannot calculate CommitHash with mergeParentHash when parentHash is null");
        }

        @Test
        @DisplayName("Calculates distinct hashes for root, child, and merge commits with the same snapshot")
        void producesDistinctHashesForRootChildAndMerge() {
            CommitHash rootHash = CommitHash.calculate(sampleSnapshot, null, null);

            CommitHash parentHash = CommitHash.of("0000000000000000000000000000000000000000000000000000000000000001");
            CommitHash childHash = CommitHash.calculate(sampleSnapshot, parentHash, null);

            CommitHash mergeParentHash =
                    CommitHash.of("0000000000000000000000000000000000000000000000000000000000000002");
            CommitHash mergeHash = CommitHash.calculate(sampleSnapshot, parentHash, mergeParentHash);

            assertThat(rootHash).isNotNull();
            assertThat(childHash).isNotNull();
            assertThat(mergeHash).isNotNull();

            assertThat(rootHash).isNotEqualTo(childHash);
            assertThat(rootHash).isNotEqualTo(mergeHash);
            assertThat(childHash).isNotEqualTo(mergeHash);

            // Re-calculating with same inputs produces identical hash (determinism)
            CommitHash rootHashAgain = CommitHash.calculate(sampleSnapshot, null, null);
            assertThat(rootHashAgain).isEqualTo(rootHash);
        }
    }
}
