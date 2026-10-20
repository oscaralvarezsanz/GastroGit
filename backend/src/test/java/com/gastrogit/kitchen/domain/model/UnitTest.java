package com.gastrogit.kitchen.domain.model;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.gastrogit.kitchen.domain.exception.InvalidQuantityException;
import java.math.BigDecimal;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.NullAndEmptySource;
import org.junit.jupiter.params.provider.ValueSource;

class UnitTest {

    @Test
    @DisplayName("Every Unit constant can be resolved via fromCode using its code")
    void everyUnitCanBeResolvedFromCode() {
        for (Unit unit : Unit.values()) {
            assertThat(Unit.fromCode(unit.getCode())).isSameAs(unit);
        }
    }

    @ParameterizedTest
    @NullAndEmptySource
    @ValueSource(strings = {"   ", "G", "oz"})
    @DisplayName("fromCode throws InvalidQuantityException on null, blank, or unknown code")
    void fromCodeThrowsOnInvalidCode(String code) {
        assertThatThrownBy(() -> Unit.fromCode(code)).isInstanceOf(InvalidQuantityException.class);
    }

    @Test
    @DisplayName("requiresAmount() is true for MASS, VOLUME, and COUNT units, and false only for TO_TASTE")
    void requiresAmountFlag() {
        for (Unit unit : Unit.values()) {
            if (unit == Unit.TO_TASTE) {
                assertThat(unit.requiresAmount()).isFalse();
                assertThat(unit.getDimension()).isEqualTo(Dimension.NONE);
            } else {
                assertThat(unit.requiresAmount()).isTrue();
                assertThat(unit.getDimension().requiresAmount()).isTrue();
            }
        }
    }

    @Test
    @DisplayName("scaleFactorToBase is non-null and positive for all measured units and null for TO_TASTE")
    void scaleFactorToBase() {
        for (Unit unit : Unit.values()) {
            if (unit == Unit.TO_TASTE) {
                assertThat(unit.getScaleFactorToBase()).isNull();
            } else {
                assertThat(unit.getScaleFactorToBase()).isNotNull().isGreaterThan(BigDecimal.ZERO);
            }
        }

        assertThat(Unit.MILLIGRAM.getScaleFactorToBase()).isEqualByComparingTo("0.001");
        assertThat(Unit.GRAM.getScaleFactorToBase()).isEqualByComparingTo("1");
        assertThat(Unit.KILOGRAM.getScaleFactorToBase()).isEqualByComparingTo("1000");
        assertThat(Unit.MILLILITER.getScaleFactorToBase()).isEqualByComparingTo("1");
        assertThat(Unit.CENTILITER.getScaleFactorToBase()).isEqualByComparingTo("10");
        assertThat(Unit.DECILITER.getScaleFactorToBase()).isEqualByComparingTo("100");
        assertThat(Unit.LITER.getScaleFactorToBase()).isEqualByComparingTo("1000");
        assertThat(Unit.TEASPOON.getScaleFactorToBase()).isEqualByComparingTo("5");
        assertThat(Unit.TABLESPOON.getScaleFactorToBase()).isEqualByComparingTo("15");
        assertThat(Unit.CUP.getScaleFactorToBase()).isEqualByComparingTo("240");
        assertThat(Unit.UNIT.getScaleFactorToBase()).isEqualByComparingTo("1");
        assertThat(Unit.PIECE.getScaleFactorToBase()).isEqualByComparingTo("1");
        assertThat(Unit.CLOVE.getScaleFactorToBase()).isEqualByComparingTo("1");
        assertThat(Unit.SLICE.getScaleFactorToBase()).isEqualByComparingTo("1");
        assertThat(Unit.PINCH.getScaleFactorToBase()).isEqualByComparingTo("1");
    }
}
