package com.gastrogit.versioning.infrastructure.out.persistence;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.util.UUID;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

class LtreePathHelperTest {

    @Test
    @DisplayName("toLabel converts UUID to c_<uuidWithoutHyphens>")
    void toLabelConvertsUuid() {
        UUID id = UUID.fromString("01234567-89ab-cdef-0123-456789abcdef");
        String label = LtreePathHelper.toLabel(id);

        assertThat(label).isEqualTo("c_0123456789abcdef0123456789abcdef");
    }

    @Test
    @DisplayName("toLabel throws NullPointerException when id is null")
    void toLabelRejectsNull() {
        assertThatThrownBy(() -> LtreePathHelper.toLabel(null))
                .isInstanceOf(NullPointerException.class)
                .hasMessageContaining("commitId must not be null");
    }

    @Test
    @DisplayName("childPath concatenates parentPath and child label")
    void childPathConcatenatesParentAndChildLabel() {
        UUID childId = UUID.fromString("11111111-2222-3333-4444-555555555555");
        String parentPath = "c_00000000111122223333444455556666";

        String childPath = LtreePathHelper.childPath(parentPath, childId);

        assertThat(childPath).isEqualTo("c_00000000111122223333444455556666.c_11111111222233334444555555555555");
    }

    @Test
    @DisplayName("childPath throws NullPointerException when parentPath or childId is null")
    void childPathRejectsNull() {
        UUID childId = UUID.randomUUID();

        assertThatThrownBy(() -> LtreePathHelper.childPath(null, childId))
                .isInstanceOf(NullPointerException.class)
                .hasMessageContaining("parentPath must not be null");

        assertThatThrownBy(() -> LtreePathHelper.childPath("c_parent", null))
                .isInstanceOf(NullPointerException.class)
                .hasMessageContaining("commitId must not be null");
    }
}
