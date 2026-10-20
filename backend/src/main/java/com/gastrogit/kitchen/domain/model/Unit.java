package com.gastrogit.kitchen.domain.model;

import com.gastrogit.kitchen.domain.exception.InvalidQuantityException;
import java.math.BigDecimal;
import java.util.Collections;
import java.util.HashMap;
import java.util.Map;

public enum Unit {
    MILLIGRAM("mg", Dimension.MASS, "0.001"),
    GRAM("g", Dimension.MASS, "1"),
    KILOGRAM("kg", Dimension.MASS, "1000"),
    MILLILITER("ml", Dimension.VOLUME, "1"),
    CENTILITER("cl", Dimension.VOLUME, "10"),
    DECILITER("dl", Dimension.VOLUME, "100"),
    LITER("l", Dimension.VOLUME, "1000"),
    TEASPOON("tsp", Dimension.VOLUME, "5"),
    TABLESPOON("tbsp", Dimension.VOLUME, "15"),
    CUP("cup", Dimension.VOLUME, "240"),
    UNIT("unit", Dimension.COUNT, "1"),
    PIECE("pc", Dimension.COUNT, "1"),
    CLOVE("clove", Dimension.COUNT, "1"),
    SLICE("slice", Dimension.COUNT, "1"),
    PINCH("pinch", Dimension.COUNT, "1"),
    TO_TASTE("to_taste", Dimension.NONE, null);

    private static final Map<String, Unit> BY_CODE;

    static {
        Map<String, Unit> map = new HashMap<>();
        for (Unit unit : values()) {
            map.put(unit.code, unit);
        }
        BY_CODE = Collections.unmodifiableMap(map);
    }

    private final String code;
    private final Dimension dimension;
    private final BigDecimal scaleFactorToBase;

    Unit(String code, Dimension dimension, String scaleFactorToBase) {
        this.code = code;
        this.dimension = dimension;
        this.scaleFactorToBase = scaleFactorToBase != null ? new BigDecimal(scaleFactorToBase) : null;
    }

    public String getCode() {
        return code;
    }

    public Dimension getDimension() {
        return dimension;
    }

    public BigDecimal getScaleFactorToBase() {
        return scaleFactorToBase;
    }

    public boolean requiresAmount() {
        return dimension.requiresAmount();
    }

    public static Unit fromCode(String code) {
        if (code == null || code.isBlank()) {
            throw new InvalidQuantityException("Unit code cannot be null or blank");
        }
        Unit unit = BY_CODE.get(code);
        if (unit == null) {
            throw new InvalidQuantityException("Unknown unit code: " + code);
        }
        return unit;
    }
}
