package com.gastrogit.kitchen.domain.model;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.gastrogit.kitchen.domain.exception.InvalidQuantityException;
import java.math.BigDecimal;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;

class QuantityTest {

    @Test
    @DisplayName("Carbonara valid measured quantities match canonical strings and preserve authored unit")
    void carbonaraValidMeasuredQuantities() {
        MeasuredQuantity guanciale = Quantity.of(150, Unit.GRAM);
        assertThat(guanciale.toCanonicalString()).isEqualTo("150:g");
        assertThat(guanciale.getUnit()).isEqualTo(Unit.GRAM);
        assertThat(guanciale.getAmount()).isEqualTo(new BigDecimal("150"));

        MeasuredQuantity pecorino = Quantity.of(new BigDecimal("0.15"), Unit.KILOGRAM);
        assertThat(pecorino.toCanonicalString()).isEqualTo("0.15:kg");
        assertThat(pecorino.getUnit()).isEqualTo(Unit.KILOGRAM);
        assertThat(pecorino.getAmount()).isEqualTo(new BigDecimal("0.15"));

        MeasuredQuantity yolks = Quantity.of(4, Unit.UNIT);
        assertThat(yolks.toCanonicalString()).isEqualTo("4:unit");
        assertThat(yolks.getUnit()).isEqualTo(Unit.UNIT);
        assertThat(yolks.getAmount()).isEqualTo(new BigDecimal("4"));

        MeasuredQuantity salt = Quantity.of(2, Unit.PINCH);
        assertThat(salt.toCanonicalString()).isEqualTo("2:pinch");
        assertThat(salt.getUnit()).isEqualTo(Unit.PINCH);
        assertThat(salt.getAmount()).isEqualTo(new BigDecimal("2"));
    }

    @Test
    @DisplayName("Scale normalisation and value equality across trailing zero variations")
    void scaleNormalisationAndValueEquality() {
        MeasuredQuantity q1 = Quantity.of(150, Unit.GRAM);
        MeasuredQuantity q2 = Quantity.of("150.0", Unit.GRAM);
        MeasuredQuantity q3 = Quantity.of("150.000", Unit.GRAM);

        assertThat(q1).isEqualTo(q2).isEqualTo(q3);
        assertThat(q1.hashCode()).isEqualTo(q2.hashCode()).isEqualTo(q3.hashCode());
        assertThat(q1.toCanonicalString()).isEqualTo("150:g");
        assertThat(q2.toCanonicalString()).isEqualTo("150:g");
        assertThat(q3.toCanonicalString()).isEqualTo("150:g");
        assertThat(q1.getAmount().scale()).isEqualTo(0);
        assertThat(q2.getAmount().scale()).isEqualTo(0);
        assertThat(q3.getAmount().scale()).isEqualTo(0);

        MeasuredQuantity kg1 = Quantity.of("0.150", Unit.KILOGRAM);
        MeasuredQuantity kg2 = Quantity.of("0.15", Unit.KILOGRAM);
        assertThat(kg1).isEqualTo(kg2);
        assertThat(kg1.getAmount().scale()).isEqualTo(2);
        assertThat(kg1.toCanonicalString()).isEqualTo("0.15:kg");

        MeasuredQuantity threeDecimals = Quantity.of("0.125", Unit.KILOGRAM);
        assertThat(threeDecimals.toCanonicalString()).isEqualTo("0.125:kg");
        assertThat(threeDecimals.getAmount().scale()).isEqualTo(3);
    }

    @Test
    @DisplayName("Unmeasured quantity (to taste) behaves correctly")
    void unmeasuredQuantityToTaste() {
        UnmeasuredQuantity toTaste = Quantity.toTaste();
        assertThat(toTaste.getUnit()).isEqualTo(Unit.TO_TASTE);
        assertThat(toTaste.toCanonicalString()).isEqualTo("to_taste");

        UnmeasuredQuantity copy = toTaste.toBuilder().build();
        assertThat(copy).isEqualTo(toTaste);
        assertThat(copy.hashCode()).isEqualTo(toTaste.hashCode());
    }

    @Test
    @DisplayName("toBuilder immutability on MeasuredQuantity")
    void toBuilderImmutability() {
        MeasuredQuantity original = Quantity.of(150, Unit.GRAM);
        MeasuredQuantity modifiedAmount =
                original.toBuilder().amount(new BigDecimal("200")).build();
        MeasuredQuantity modifiedUnit = original.toBuilder().unit(Unit.KILOGRAM).build();

        assertThat(original.getAmount()).isEqualTo(new BigDecimal("150"));
        assertThat(original.getUnit()).isEqualTo(Unit.GRAM);

        assertThat(modifiedAmount.getAmount()).isEqualTo(new BigDecimal("200"));
        assertThat(modifiedAmount.getUnit()).isEqualTo(Unit.GRAM);

        assertThat(modifiedUnit.getAmount()).isEqualTo(new BigDecimal("150"));
        assertThat(modifiedUnit.getUnit()).isEqualTo(Unit.KILOGRAM);
    }

    @Test
    @DisplayName("Exhaustive pattern matching without default branch")
    void exhaustivePatternMatching() {
        Quantity measured = Quantity.of(100, Unit.GRAM);
        Quantity unmeasured = Quantity.toTaste();

        String measuredResult = describeQuantity(measured);
        String unmeasuredResult = describeQuantity(unmeasured);

        assertThat(measuredResult).isEqualTo("Measured: 100:g");
        assertThat(unmeasuredResult).isEqualTo("Unmeasured: to_taste");
    }

    private String describeQuantity(Quantity quantity) {
        return switch (quantity) {
            case MeasuredQuantity m -> "Measured: " + m.toCanonicalString();
            case UnmeasuredQuantity u -> "Unmeasured: " + u.toCanonicalString();
        };
    }

    @Test
    @DisplayName("MeasuredQuantity constructor rejects null amount or unit")
    void measuredQuantityRejectsNulls() {
        assertThatThrownBy(() -> MeasuredQuantity.builder()
                        .amount(new BigDecimal("10"))
                        .unit(null)
                        .build())
                .isInstanceOf(InvalidQuantityException.class)
                .hasMessageContaining("Unit must not be null");

        assertThatThrownBy(() ->
                        MeasuredQuantity.builder().amount(null).unit(Unit.GRAM).build())
                .isInstanceOf(InvalidQuantityException.class)
                .hasMessageContaining("Amount must not be null");

        assertThatThrownBy(() -> new MeasuredQuantity(null, Unit.GRAM))
                .isInstanceOf(InvalidQuantityException.class)
                .hasMessageContaining("Amount must not be null");

        assertThatThrownBy(() -> new MeasuredQuantity(new BigDecimal("10"), null))
                .isInstanceOf(InvalidQuantityException.class)
                .hasMessageContaining("Unit must not be null");
    }

    @ParameterizedTest
    @ValueSource(strings = {"0", "0.000", "-10", "-0.001"})
    @DisplayName("MeasuredQuantity rejects non-positive amounts")
    void measuredQuantityRejectsNonPositiveAmounts(String amount) {
        assertThatThrownBy(() -> Quantity.of(new BigDecimal(amount), Unit.GRAM))
                .isInstanceOf(InvalidQuantityException.class)
                .hasMessageContaining("strictly positive");
    }

    @ParameterizedTest
    @ValueSource(strings = {"0.1234", "1.0001", "10.99999"})
    @DisplayName("MeasuredQuantity rejects amounts with more than 3 decimal places")
    void measuredQuantityRejectsMoreThanThreeDecimals(String amount) {
        assertThatThrownBy(() -> Quantity.of(new BigDecimal(amount), Unit.GRAM))
                .isInstanceOf(InvalidQuantityException.class)
                .hasMessageContaining("cannot have more than 3 decimal places");
    }

    @Test
    @DisplayName("MeasuredQuantity accepts amounts with trailing zeroes beyond 3 decimals that normalize <= 3")
    void measuredQuantityAcceptsTrailingZerosBeyondThreeDecimals() {
        MeasuredQuantity quantity = Quantity.of(new BigDecimal("1.1230"), Unit.GRAM);
        assertThat(quantity.getAmount().scale()).isEqualTo(3);
        assertThat(quantity.toCanonicalString()).isEqualTo("1.123:g");

        MeasuredQuantity quantity2 = Quantity.of(new BigDecimal("2.50000"), Unit.GRAM);
        assertThat(quantity2.getAmount().scale()).isEqualTo(1);
        assertThat(quantity2.toCanonicalString()).isEqualTo("2.5:g");
    }

    @Test
    @DisplayName("MeasuredQuantity rejects Unit.TO_TASTE")
    void measuredQuantityRejectsUnmeasuredUnit() {
        assertThatThrownBy(() -> Quantity.of(new BigDecimal("10"), Unit.TO_TASTE))
                .isInstanceOf(InvalidQuantityException.class)
                .hasMessageContaining("does not accept a numeric amount");
    }

    @Test
    @DisplayName("UnmeasuredQuantity rejects null or measured units")
    void unmeasuredQuantityRejectsInvalidUnits() {
        assertThatThrownBy(() -> UnmeasuredQuantity.builder().unit(null).build())
                .isInstanceOf(InvalidQuantityException.class)
                .hasMessageContaining("Unit must not be null");

        assertThatThrownBy(() -> UnmeasuredQuantity.builder().unit(Unit.GRAM).build())
                .isInstanceOf(InvalidQuantityException.class)
                .hasMessageContaining("requires a numeric amount");

        assertThatThrownBy(() -> new UnmeasuredQuantity(Unit.PINCH))
                .isInstanceOf(InvalidQuantityException.class)
                .hasMessageContaining("requires a numeric amount");
    }

    @Test
    @DisplayName("Quantity.of with invalid String amount throws InvalidQuantityException")
    void quantityOfWithInvalidStringThrows() {
        assertThatThrownBy(() -> Quantity.of("not-a-number", Unit.GRAM)).isInstanceOf(InvalidQuantityException.class);

        assertThatThrownBy(() -> Quantity.of((String) null, Unit.GRAM)).isInstanceOf(InvalidQuantityException.class);
    }
}
