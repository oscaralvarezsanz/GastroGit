package com.gastrogit.kitchen.domain.model;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.gastrogit.kitchen.domain.exception.InvalidCookingStepException;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.junit.jupiter.params.provider.NullAndEmptySource;
import org.junit.jupiter.params.provider.ValueSource;

class TemperatureTest {

    @ParameterizedTest
    @CsvSource({"-50, -50:C", "0, 0:C", "100, 100:C", "180, 180:C", "500, 500:C"})
    @DisplayName("Creates valid Celsius temperatures and formats canonical strings")
    void createsValidCelsiusTemperatures(int degrees, String expectedCanonical) {
        Temperature temp = Temperature.celsius(degrees);
        assertThat(temp.getDegrees()).isEqualTo(degrees);
        assertThat(temp.getUnit()).isEqualTo(TemperatureUnit.CELSIUS);
        assertThat(temp.toCanonicalString()).isEqualTo(expectedCanonical);
    }

    @ParameterizedTest
    @CsvSource({"-58, -58:F", "32, 32:F", "350, 350:F", "932, 932:F"})
    @DisplayName("Creates valid Fahrenheit temperatures and formats canonical strings")
    void createsValidFahrenheitTemperatures(int degrees, String expectedCanonical) {
        Temperature temp = Temperature.fahrenheit(degrees);
        assertThat(temp.getDegrees()).isEqualTo(degrees);
        assertThat(temp.getUnit()).isEqualTo(TemperatureUnit.FAHRENHEIT);
        assertThat(temp.toCanonicalString()).isEqualTo(expectedCanonical);
    }

    @Test
    @DisplayName("TemperatureUnit.fromCode matches valid codes case-sensitively")
    void temperatureUnitFromCodeSucceedsForValidCodes() {
        assertThat(TemperatureUnit.fromCode("C")).isEqualTo(TemperatureUnit.CELSIUS);
        assertThat(TemperatureUnit.fromCode("F")).isEqualTo(TemperatureUnit.FAHRENHEIT);
    }

    @ParameterizedTest
    @NullAndEmptySource
    @ValueSource(strings = {"   ", "c", "f", "K", "celsius", "CELSIUS"})
    @DisplayName("TemperatureUnit.fromCode throws for invalid, lowercase, or unknown codes")
    void temperatureUnitFromCodeThrowsForInvalid(String code) {
        assertThatThrownBy(() -> TemperatureUnit.fromCode(code)).isInstanceOf(InvalidCookingStepException.class);
    }

    @ParameterizedTest
    @ValueSource(ints = {-51, -100, 501, 1000})
    @DisplayName("Rejects Celsius temperatures out of culinary range [-50, 500]")
    void rejectsCelsiusOutOfRange(int degrees) {
        assertThatThrownBy(() -> Temperature.celsius(degrees))
                .isInstanceOf(InvalidCookingStepException.class)
                .hasMessageContaining("out of range");
    }

    @ParameterizedTest
    @ValueSource(ints = {-59, -100, 933, 2000})
    @DisplayName("Rejects Fahrenheit temperatures out of culinary range [-58, 932]")
    void rejectsFahrenheitOutOfRange(int degrees) {
        assertThatThrownBy(() -> Temperature.fahrenheit(degrees))
                .isInstanceOf(InvalidCookingStepException.class)
                .hasMessageContaining("out of range");
    }

    @Test
    @DisplayName("Rejects null unit")
    void rejectsNullUnit() {
        assertThatThrownBy(() -> Temperature.of(180, null))
                .isInstanceOf(InvalidCookingStepException.class)
                .hasMessage("Temperature unit must not be null");
    }

    @Test
    @DisplayName("Supports equality, builder, and toBuilder")
    void supportsEqualityAndBuilder() {
        Temperature t1 =
                Temperature.builder().degrees(180).unit(TemperatureUnit.CELSIUS).build();
        Temperature t2 = Temperature.celsius(180);

        assertThat(t1).isEqualTo(t2);
        assertThat(t1.hashCode()).isEqualTo(t2.hashCode());

        Temperature modified = t1.toBuilder().degrees(200).build();
        assertThat(modified.getDegrees()).isEqualTo(200);
        assertThat(modified.toCanonicalString()).isEqualTo("200:C");
    }
}
