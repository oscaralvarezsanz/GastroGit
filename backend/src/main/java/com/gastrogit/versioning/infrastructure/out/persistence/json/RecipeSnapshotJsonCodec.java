package com.gastrogit.versioning.infrastructure.out.persistence.json;

import com.fasterxml.jackson.annotation.JsonInclude;
import com.gastrogit.kitchen.domain.model.CookingMetadata;
import com.gastrogit.kitchen.domain.model.CookingStep;
import com.gastrogit.kitchen.domain.model.Difficulty;
import com.gastrogit.kitchen.domain.model.IngredientSlug;
import com.gastrogit.kitchen.domain.model.MeasuredQuantity;
import com.gastrogit.kitchen.domain.model.MediaRef;
import com.gastrogit.kitchen.domain.model.Quantity;
import com.gastrogit.kitchen.domain.model.RecipeIngredient;
import com.gastrogit.kitchen.domain.model.RecipeSnapshot;
import com.gastrogit.kitchen.domain.model.StepId;
import com.gastrogit.kitchen.domain.model.Temperature;
import com.gastrogit.kitchen.domain.model.TemperatureUnit;
import com.gastrogit.kitchen.domain.model.Unit;
import com.gastrogit.kitchen.domain.model.UnmeasuredQuantity;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import org.springframework.stereotype.Component;
import tools.jackson.databind.ObjectMapper;

@Component
public class RecipeSnapshotJsonCodec {

    private final ObjectMapper objectMapper;

    public RecipeSnapshotJsonCodec() {
        this.objectMapper = new ObjectMapper();
    }

    public RecipeSnapshotJsonCodec(ObjectMapper objectMapper) {
        this.objectMapper = objectMapper;
    }

    public String toJson(RecipeSnapshot snapshot) {
        if (snapshot == null) {
            throw new IllegalArgumentException("RecipeSnapshot must not be null");
        }
        try {
            SnapshotDocument document = toDocument(snapshot);
            return objectMapper.writeValueAsString(document);
        } catch (Exception e) {
            throw new IllegalArgumentException("Failed to serialise RecipeSnapshot to JSON", e);
        }
    }

    public RecipeSnapshot fromJson(String json) {
        if (json == null || json.isBlank()) {
            throw new IllegalArgumentException("JSON string must not be null or blank");
        }
        try {
            SnapshotDocument document = objectMapper.readValue(json, SnapshotDocument.class);
            return toDomain(document);
        } catch (Exception e) {
            throw new IllegalArgumentException("Failed to deserialise RecipeSnapshot from JSON", e);
        }
    }

    public MediaRef mediaRefFromJson(String json) {
        if (json == null || json.isBlank()) {
            throw new IllegalArgumentException("JSON string must not be null or blank");
        }
        try {
            MediaRefDocument document = objectMapper.readValue(json, MediaRefDocument.class);
            return toMediaRef(document);
        } catch (Exception e) {
            throw new IllegalArgumentException("Failed to deserialise MediaRef from JSON", e);
        }
    }

    private SnapshotDocument toDocument(RecipeSnapshot snapshot) {
        List<IngredientDocument> ingredients = snapshot.getIngredients().stream()
                .map(this::toIngredientDocument)
                .toList();

        List<StepDocument> steps =
                snapshot.getSteps().stream().map(this::toStepDocument).toList();

        MetadataDocument metadata = toMetadataDocument(snapshot.getMetadata());
        MediaRefDocument coverPhoto = toMediaRefDocument(snapshot.getCoverPhoto());

        return new SnapshotDocument(ingredients, steps, metadata, coverPhoto);
    }

    private IngredientDocument toIngredientDocument(RecipeIngredient ingredient) {
        QuantityDocument quantity = toQuantityDocument(ingredient.getQuantity());
        return new IngredientDocument(
                ingredient.getSlug().getValue(),
                ingredient.getName(),
                quantity,
                ingredient.getPreparation(),
                ingredient.isOptional(),
                ingredient.isAnchor());
    }

    private QuantityDocument toQuantityDocument(Quantity quantity) {
        String amount =
                (quantity instanceof MeasuredQuantity mq) ? mq.getAmount().toPlainString() : null;
        String unit = quantity.getUnit().getCode();
        return new QuantityDocument(amount, unit);
    }

    private StepDocument toStepDocument(CookingStep step) {
        TemperatureDocument temperature = (step.getTemperature() != null)
                ? new TemperatureDocument(
                        step.getTemperature().getDegrees(),
                        step.getTemperature().getUnit().getCode())
                : null;

        return new StepDocument(
                step.getId().getValue(),
                step.getStepNumber(),
                step.getInstruction(),
                step.getDurationSeconds(),
                temperature,
                toMediaRefDocument(step.getPhoto()));
    }

    private MediaRefDocument toMediaRefDocument(MediaRef ref) {
        if (ref == null) {
            return null;
        }
        return new MediaRefDocument(
                ref.getMediaId().toString(), ref.getSha256(), ref.getWidth(), ref.getHeight(), ref.getAltText());
    }

    private MetadataDocument toMetadataDocument(CookingMetadata metadata) {
        return new MetadataDocument(
                metadata.getServings(),
                metadata.getPrepTimeMinutes(),
                metadata.getCookTimeMinutes(),
                metadata.getDifficulty().name(),
                metadata.getNotes());
    }

    private RecipeSnapshot toDomain(SnapshotDocument document) {
        if (document == null) {
            throw new IllegalArgumentException("SnapshotDocument must not be null");
        }

        CookingMetadata metadata = toCookingMetadata(document.metadata());

        List<RecipeIngredient> ingredients = new ArrayList<>();
        if (document.ingredients() != null) {
            for (IngredientDocument ingDoc : document.ingredients()) {
                ingredients.add(toRecipeIngredient(ingDoc));
            }
        }

        List<CookingStep> steps = new ArrayList<>();
        if (document.steps() != null) {
            for (StepDocument stepDoc : document.steps()) {
                steps.add(toCookingStep(stepDoc));
            }
        }

        return RecipeSnapshot.builder()
                .ingredients(ingredients)
                .steps(steps)
                .metadata(metadata)
                .coverPhoto(toMediaRef(document.coverPhoto()))
                .build();
    }

    private RecipeIngredient toRecipeIngredient(IngredientDocument ingDoc) {
        Quantity quantity = toQuantity(ingDoc.quantity());
        return RecipeIngredient.builder()
                .slug(IngredientSlug.of(ingDoc.slug()))
                .name(ingDoc.name())
                .quantity(quantity)
                .preparation(ingDoc.preparation())
                .optional(ingDoc.optional())
                .anchor(ingDoc.anchor())
                .build();
    }

    private Quantity toQuantity(QuantityDocument qtyDoc) {
        if (qtyDoc == null) {
            throw new IllegalArgumentException("QuantityDocument must not be null");
        }
        Unit unit = Unit.fromCode(qtyDoc.unit());
        if (qtyDoc.amount() != null) {
            return Quantity.of(new BigDecimal(qtyDoc.amount()), unit);
        } else {
            return new UnmeasuredQuantity(unit);
        }
    }

    private CookingStep toCookingStep(StepDocument stepDoc) {
        Temperature temperature = null;
        if (stepDoc.temperature() != null) {
            temperature = Temperature.of(
                    stepDoc.temperature().degrees(),
                    TemperatureUnit.fromCode(stepDoc.temperature().unit()));
        }
        return CookingStep.builder()
                .id(StepId.of(stepDoc.id()))
                .stepNumber(stepDoc.stepNumber())
                .instruction(stepDoc.instruction())
                .durationSeconds(stepDoc.durationSeconds())
                .temperature(temperature)
                .photo(toMediaRef(stepDoc.photo()))
                .build();
    }

    private MediaRef toMediaRef(MediaRefDocument doc) {
        if (doc == null) {
            return null;
        }
        return new MediaRef(UUID.fromString(doc.mediaId()), doc.sha256(), doc.width(), doc.height(), doc.altText());
    }

    private CookingMetadata toCookingMetadata(MetadataDocument metaDoc) {
        if (metaDoc == null) {
            throw new IllegalArgumentException("MetadataDocument must not be null");
        }
        return CookingMetadata.builder()
                .servings(metaDoc.servings())
                .prepTimeMinutes(metaDoc.prepTimeMinutes())
                .cookTimeMinutes(metaDoc.cookTimeMinutes())
                .difficulty(Difficulty.valueOf(metaDoc.difficulty()))
                .notes(metaDoc.notes())
                .build();
    }

    @JsonInclude(JsonInclude.Include.NON_NULL)
    public record SnapshotDocument(
            List<IngredientDocument> ingredients,
            List<StepDocument> steps,
            MetadataDocument metadata,
            MediaRefDocument coverPhoto) {}

    public record IngredientDocument(
            String slug,
            String name,
            QuantityDocument quantity,
            String preparation,
            boolean optional,
            boolean anchor) {}

    public record QuantityDocument(String amount, String unit) {}

    @JsonInclude(JsonInclude.Include.NON_NULL)
    public record StepDocument(
            String id,
            int stepNumber,
            String instruction,
            Integer durationSeconds,
            TemperatureDocument temperature,
            MediaRefDocument photo) {}

    @JsonInclude(JsonInclude.Include.NON_NULL)
    public record MediaRefDocument(String mediaId, String sha256, Integer width, Integer height, String altText) {}

    public record TemperatureDocument(int degrees, String unit) {}

    public record MetadataDocument(
            int servings, int prepTimeMinutes, int cookTimeMinutes, String difficulty, String notes) {}
}
