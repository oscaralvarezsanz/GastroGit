import 'package:flutter/foundation.dart';
import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/design_system/domain/models/media_ref_view.dart';
import 'package:gastrogit/design_system/domain/models/quantity_view.dart';
import 'package:gastrogit/design_system/domain/models/step_view.dart';
import 'package:gastrogit/design_system/domain/models/temperature_view.dart';
import 'package:gastrogit/features/recipes/domain/models/cooking_metadata_view.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_snapshot_view.dart';

/// Semantic kind of ingredient shift (ADR-019 §2).
enum IngredientShiftKind {
  added('+'),
  removed('−'),
  increased('+'),
  decreased('−'),
  swapped('⇄'),
  blended('⇄'),
  noteChanged('✎');

  const IngredientShiftKind(this.symbol);
  final String symbol;
}

/// Representation of an ingredient change between two snapshots.
@immutable
class IngredientShift {
  const IngredientShift({
    required this.kind,
    required this.symbol,
    this.before,
    this.after,
    this.deltaPercent,
    this.noteChanged = false,
    this.reducedFrom,
    this.reducedTo,
    this.added,
  });

  factory IngredientShift.added(IngredientView ingredient) {
    return IngredientShift(
      kind: IngredientShiftKind.added,
      symbol: IngredientShiftKind.added.symbol,
      after: ingredient,
    );
  }

  factory IngredientShift.removed(IngredientView ingredient) {
    return IngredientShift(
      kind: IngredientShiftKind.removed,
      symbol: IngredientShiftKind.removed.symbol,
      before: ingredient,
    );
  }

  factory IngredientShift.swapped({
    required IngredientView from,
    required IngredientView to,
  }) {
    return IngredientShift(
      kind: IngredientShiftKind.swapped,
      symbol: IngredientShiftKind.swapped.symbol,
      before: from,
      after: to,
    );
  }

  factory IngredientShift.blended({
    required IngredientView reducedFrom,
    required IngredientView reducedTo,
    required IngredientView added,
  }) {
    return IngredientShift(
      kind: IngredientShiftKind.blended,
      symbol: IngredientShiftKind.blended.symbol,
      reducedFrom: reducedFrom,
      reducedTo: reducedTo,
      added: added,
    );
  }

  factory IngredientShift.quantityChanged({
    required IngredientView before,
    required IngredientView after,
    required double deltaPercent,
    bool noteChanged = false,
  }) {
    final kind = deltaPercent >= 0
        ? IngredientShiftKind.increased
        : IngredientShiftKind.decreased;
    return IngredientShift(
      kind: kind,
      symbol: kind.symbol,
      before: before,
      after: after,
      deltaPercent: deltaPercent,
      noteChanged: noteChanged,
    );
  }

  factory IngredientShift.noteChanged({
    required IngredientView before,
    required IngredientView after,
  }) {
    return IngredientShift(
      kind: IngredientShiftKind.noteChanged,
      symbol: IngredientShiftKind.noteChanged.symbol,
      before: before,
      after: after,
      noteChanged: true,
    );
  }

  final IngredientShiftKind kind;
  final String symbol;
  final IngredientView? before;
  final IngredientView? after;
  final double? deltaPercent;
  final bool noteChanged;
  final IngredientView? reducedFrom;
  final IngredientView? reducedTo;
  final IngredientView? added;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IngredientShift &&
          runtimeType == other.runtimeType &&
          kind == other.kind &&
          symbol == other.symbol &&
          before == other.before &&
          after == other.after &&
          deltaPercent == other.deltaPercent &&
          noteChanged == other.noteChanged &&
          reducedFrom == other.reducedFrom &&
          reducedTo == other.reducedTo &&
          added == other.added;

  @override
  int get hashCode => Object.hash(
    kind,
    symbol,
    before,
    after,
    deltaPercent,
    noteChanged,
    reducedFrom,
    reducedTo,
    added,
  );

  @override
  String toString() =>
      'IngredientShift(kind: $kind, symbol: $symbol, before: ${before?.name}, after: ${after?.name})';
}

/// Semantic kind of technique delta (ADR-019 §2).
enum TechniqueDeltaKind {
  stepAdded('+'),
  stepRemoved('−'),
  tempChanged('🌡'),
  durationChanged('⏱'),
  reordered('↕'),
  instructionRefined('✎'),
  photoChanged('📷');

  const TechniqueDeltaKind(this.symbol);
  final String symbol;
}

/// Badge representing a single procedural change inside a step.
@immutable
sealed class TechniqueBadge {
  const TechniqueBadge({required this.kind, required this.symbol});

  final TechniqueDeltaKind kind;
  final String symbol;
}

@immutable
final class TempDelta extends TechniqueBadge {
  const TempDelta(this.from, this.to)
    : super(kind: TechniqueDeltaKind.tempChanged, symbol: '🌡');

  final TemperatureView? from;
  final TemperatureView? to;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TempDelta &&
          runtimeType == other.runtimeType &&
          from == other.from &&
          to == other.to;

  @override
  int get hashCode => Object.hash(from, to);

  @override
  String toString() => 'TempDelta($from → $to)';
}

@immutable
final class TimingDelta extends TechniqueBadge {
  const TimingDelta(this.fromSeconds, this.toSeconds)
    : super(kind: TechniqueDeltaKind.durationChanged, symbol: '⏱');

  final int? fromSeconds;
  final int? toSeconds;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TimingDelta &&
          runtimeType == other.runtimeType &&
          fromSeconds == other.fromSeconds &&
          toSeconds == other.toSeconds;

  @override
  int get hashCode => Object.hash(fromSeconds, toSeconds);

  @override
  String toString() => 'TimingDelta($fromSeconds s → $toSeconds s)';
}

@immutable
final class OrderDelta extends TechniqueBadge {
  const OrderDelta(this.fromNumber, this.toNumber)
    : super(kind: TechniqueDeltaKind.reordered, symbol: '↕');

  final int fromNumber;
  final int toNumber;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrderDelta &&
          runtimeType == other.runtimeType &&
          fromNumber == other.fromNumber &&
          toNumber == other.toNumber;

  @override
  int get hashCode => Object.hash(fromNumber, toNumber);

  @override
  String toString() => 'OrderDelta(Step $fromNumber → Step $toNumber)';
}

@immutable
final class InstructionDelta extends TechniqueBadge {
  const InstructionDelta(this.before, this.after)
    : super(kind: TechniqueDeltaKind.instructionRefined, symbol: '✎');

  final String before;
  final String after;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InstructionDelta &&
          runtimeType == other.runtimeType &&
          before == other.before &&
          after == other.after;

  @override
  int get hashCode => Object.hash(before, after);

  @override
  String toString() => 'InstructionDelta("$before" → "$after")';
}

@immutable
final class PhotoDelta extends TechniqueBadge {
  const PhotoDelta(this.from, this.to)
    : super(kind: TechniqueDeltaKind.photoChanged, symbol: '📷');

  final MediaRefView? from;
  final MediaRefView? to;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PhotoDelta &&
          runtimeType == other.runtimeType &&
          from == other.from &&
          to == other.to;

  @override
  int get hashCode => Object.hash(from, to);

  @override
  String toString() => 'PhotoDelta(${from?.mediaId} → ${to?.mediaId})';
}

/// Representation of a step technique delta between two snapshots.
@immutable
class TechniqueDelta {
  const TechniqueDelta({
    required this.kind,
    required this.symbol,
    this.stepId,
    this.stepNumber,
    this.badges = const [],
    this.addedStep,
    this.removedStep,
  });

  factory TechniqueDelta.modified({
    required String stepId,
    required int stepNumber,
    required List<TechniqueBadge> badges,
  }) {
    final primaryKind = badges.isNotEmpty
        ? badges.first.kind
        : TechniqueDeltaKind.instructionRefined;
    return TechniqueDelta(
      kind: primaryKind,
      symbol: primaryKind.symbol,
      stepId: stepId,
      stepNumber: stepNumber,
      badges: badges,
    );
  }

  factory TechniqueDelta.stepAdded(StepView step) {
    return TechniqueDelta(
      kind: TechniqueDeltaKind.stepAdded,
      symbol: TechniqueDeltaKind.stepAdded.symbol,
      stepId: step.id,
      stepNumber: step.number,
      addedStep: step,
    );
  }

  factory TechniqueDelta.stepRemoved(StepView step) {
    return TechniqueDelta(
      kind: TechniqueDeltaKind.stepRemoved,
      symbol: TechniqueDeltaKind.stepRemoved.symbol,
      stepId: step.id,
      stepNumber: step.number,
      removedStep: step,
    );
  }

  final TechniqueDeltaKind kind;
  final String symbol;
  final String? stepId;
  final int? stepNumber;
  final List<TechniqueBadge> badges;
  final StepView? addedStep;
  final StepView? removedStep;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TechniqueDelta &&
          runtimeType == other.runtimeType &&
          kind == other.kind &&
          symbol == other.symbol &&
          stepId == other.stepId &&
          stepNumber == other.stepNumber &&
          listEquals(badges, other.badges) &&
          addedStep == other.addedStep &&
          removedStep == other.removedStep;

  @override
  int get hashCode => Object.hash(
    kind,
    symbol,
    stepId,
    stepNumber,
    Object.hashAll(badges),
    addedStep,
    removedStep,
  );

  @override
  String toString() =>
      'TechniqueDelta(kind: $kind, symbol: $symbol, stepId: $stepId, badges: $badges)';
}

/// Representation of a metadata delta between two snapshots.
@immutable
class MetadataDelta {
  const MetadataDelta({
    required this.field,
    required this.from,
    required this.to,
  });

  final String field;
  final Object? from;
  final Object? to;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MetadataDelta &&
          runtimeType == other.runtimeType &&
          field == other.field &&
          from == other.from &&
          to == other.to;

  @override
  int get hashCode => Object.hash(field, from, to);

  @override
  String toString() => 'MetadataDelta(field: $field, from: $from, to: $to)';
}

/// Visual Diff result containing ingredient shifts, technique deltas, and metadata deltas.
@immutable
class CulinaryVisualDiff {
  const CulinaryVisualDiff({
    this.ingredientShifts = const [],
    this.techniqueDeltas = const [],
    this.metadataDeltas = const [],
    this.coverPhotoChanged = false,
  });

  final List<IngredientShift> ingredientShifts;
  final List<TechniqueDelta> techniqueDeltas;
  final List<MetadataDelta> metadataDeltas;
  final bool coverPhotoChanged;

  /// Returns `false` if and only if base and target snapshots have identical semantic content.
  bool get hasChanges =>
      coverPhotoChanged ||
      ingredientShifts.isNotEmpty ||
      techniqueDeltas.isNotEmpty ||
      metadataDeltas.isNotEmpty;
}

/// Pure domain comparator for computing Culinary Visual Diffs (ADR-019 §2).
abstract final class CulinarySnapshotComparator {
  static const Map<String, double> _massFactors = {
    'mg': 0.001,
    'g': 1.0,
    'kg': 1000.0,
  };

  static const Map<String, double> _volumeFactors = {
    'ml': 1.0,
    'cl': 10.0,
    'dl': 100.0,
    'l': 1000.0,
    'tsp': 5.0,
    'tbsp': 15.0,
    'cup': 240.0,
  };

  static String _unitDimension(String unitCode) {
    final u = unitCode.toLowerCase();
    if (_massFactors.containsKey(u)) return 'mass';
    if (_volumeFactors.containsKey(u)) return 'volume';
    return u;
  }

  static double? _toBaseQuantity(QuantityView quantity) {
    if (quantity.amount == null) return null;
    final u = quantity.unitCode.toLowerCase();
    if (_massFactors.containsKey(u)) {
      return quantity.amount! * _massFactors[u]!;
    }
    if (_volumeFactors.containsKey(u)) {
      return quantity.amount! * _volumeFactors[u]!;
    }
    return quantity.amount!;
  }

  static bool _sameMedia(MediaRefView? a, MediaRefView? b) {
    return a?.mediaId == b?.mediaId &&
        (a?.altText?.trim() ?? '') == (b?.altText?.trim() ?? '');
  }

  /// Compares [base] snapshot against [target] snapshot to compute the [CulinaryVisualDiff].
  static CulinaryVisualDiff compare(
    RecipeSnapshotView base,
    RecipeSnapshotView target,
  ) {
    final coverPhotoChanged = !_sameMedia(base.coverPhoto, target.coverPhoto);
    final ingredientShifts = _compareIngredients(
      base.ingredients,
      target.ingredients,
    );
    final techniqueDeltas = _compareSteps(base.steps, target.steps);
    final metadataDeltas = _compareMetadata(base.metadata, target.metadata);

    return CulinaryVisualDiff(
      ingredientShifts: ingredientShifts,
      techniqueDeltas: techniqueDeltas,
      metadataDeltas: metadataDeltas,
      coverPhotoChanged: coverPhotoChanged,
    );
  }

  static List<IngredientShift> _compareIngredients(
    List<IngredientView> baseIngredients,
    List<IngredientView> targetIngredients,
  ) {
    final baseMap = {for (final ing in baseIngredients) ing.slug: ing};
    final targetMap = {for (final ing in targetIngredients) ing.slug: ing};

    final removedSlugs = baseMap.keys
        .where((s) => !targetMap.containsKey(s))
        .toList();
    final addedSlugs = targetMap.keys
        .where((s) => !baseMap.containsKey(s))
        .toList();
    final commonSlugs = baseMap.keys
        .where((s) => targetMap.containsKey(s))
        .toList();

    final shifts = <IngredientShift>[];

    // Single swap detection: 1 removed and 1 added
    if (removedSlugs.length == 1 &&
        addedSlugs.length == 1 &&
        commonSlugs.isNotEmpty) {
      // Check if they are swapped
      final removed = baseMap[removedSlugs.first]!;
      final added = targetMap[addedSlugs.first]!;
      shifts.add(IngredientShift.swapped(from: removed, to: added));
      removedSlugs.clear();
      addedSlugs.clear();
    } else if (removedSlugs.length == 1 &&
        addedSlugs.length == 1 &&
        commonSlugs.isEmpty) {
      final removed = baseMap[removedSlugs.first]!;
      final added = targetMap[addedSlugs.first]!;
      shifts.add(IngredientShift.swapped(from: removed, to: added));
      removedSlugs.clear();
      addedSlugs.clear();
    }

    final handledAddedSlugs = <String>{};
    final handledCommonSlugs = <String>{};

    // Partial blend / swap detection:
    // If one ingredient's amount decreased while a new ingredient was added in the same unit dimension
    for (final commonSlug in commonSlugs) {
      final baseIng = baseMap[commonSlug]!;
      final targetIng = targetMap[commonSlug]!;
      final baseVal = _toBaseQuantity(baseIng.quantity);
      final targetVal = _toBaseQuantity(targetIng.quantity);

      if (baseVal != null && targetVal != null && targetVal < baseVal) {
        final dim = _unitDimension(baseIng.quantity.unitCode);
        // Look for an added ingredient with the same dimension
        IngredientView? matchingAdded;
        for (final addSlug in addedSlugs) {
          if (handledAddedSlugs.contains(addSlug)) continue;
          final addIng = targetMap[addSlug]!;
          if (_unitDimension(addIng.quantity.unitCode) == dim) {
            matchingAdded = addIng;
            break;
          }
        }

        if (matchingAdded != null) {
          shifts.add(
            IngredientShift.blended(
              reducedFrom: baseIng,
              reducedTo: targetIng,
              added: matchingAdded,
            ),
          );
          handledAddedSlugs.add(matchingAdded.slug);
          handledCommonSlugs.add(commonSlug);
        }
      }
    }

    // Process remaining common slugs
    for (final slug in commonSlugs) {
      if (handledCommonSlugs.contains(slug)) continue;

      final before = baseMap[slug]!;
      final after = targetMap[slug]!;

      final beforeVal = _toBaseQuantity(before.quantity);
      final afterVal = _toBaseQuantity(after.quantity);

      final noteChanged =
          before.preparation != after.preparation ||
          before.optional != after.optional ||
          before.anchor != after.anchor;

      if (beforeVal != null && afterVal != null) {
        if ((beforeVal - afterVal).abs() > 0.0001) {
          final deltaPercent = ((afterVal - beforeVal) / beforeVal) * 100.0;
          shifts.add(
            IngredientShift.quantityChanged(
              before: before,
              after: after,
              deltaPercent: deltaPercent,
              noteChanged: noteChanged,
            ),
          );
        } else if (noteChanged) {
          shifts.add(IngredientShift.noteChanged(before: before, after: after));
        }
      } else if (beforeVal == null && afterVal == null) {
        // Both to_taste
        if (noteChanged) {
          shifts.add(IngredientShift.noteChanged(before: before, after: after));
        }
      } else {
        // One is to_taste, the other is measured
        final deltaPercent = afterVal != null ? 100.0 : -100.0;
        shifts.add(
          IngredientShift.quantityChanged(
            before: before,
            after: after,
            deltaPercent: deltaPercent,
            noteChanged: noteChanged,
          ),
        );
      }
    }

    // Remaining added slugs
    for (final slug in addedSlugs) {
      if (!handledAddedSlugs.contains(slug)) {
        shifts.add(IngredientShift.added(targetMap[slug]!));
      }
    }

    // Remaining removed slugs
    for (final slug in removedSlugs) {
      shifts.add(IngredientShift.removed(baseMap[slug]!));
    }

    return shifts;
  }

  static List<TechniqueDelta> _compareSteps(
    List<StepView> baseSteps,
    List<StepView> targetSteps,
  ) {
    final baseMap = {for (final step in baseSteps) step.id: step};
    final targetMap = {for (final step in targetSteps) step.id: step};

    final deltas = <TechniqueDelta>[];

    for (final step in targetSteps) {
      if (!baseMap.containsKey(step.id)) {
        deltas.add(TechniqueDelta.stepAdded(step));
      } else {
        final baseStep = baseMap[step.id]!;
        final badges = <TechniqueBadge>[];

        if (baseStep.temperature != step.temperature) {
          badges.add(TempDelta(baseStep.temperature, step.temperature));
        }

        if (baseStep.durationSeconds != step.durationSeconds) {
          badges.add(
            TimingDelta(baseStep.durationSeconds, step.durationSeconds),
          );
        }

        if (baseStep.number != step.number) {
          badges.add(OrderDelta(baseStep.number, step.number));
        }

        if (baseStep.instruction != step.instruction) {
          badges.add(InstructionDelta(baseStep.instruction, step.instruction));
        }

        if (!_sameMedia(baseStep.photo, step.photo)) {
          badges.add(PhotoDelta(baseStep.photo, step.photo));
        }

        if (badges.isNotEmpty) {
          deltas.add(
            TechniqueDelta.modified(
              stepId: step.id,
              stepNumber: step.number,
              badges: badges,
            ),
          );
        }
      }
    }

    for (final step in baseSteps) {
      if (!targetMap.containsKey(step.id)) {
        deltas.add(TechniqueDelta.stepRemoved(step));
      }
    }

    return deltas;
  }

  static List<MetadataDelta> _compareMetadata(
    CookingMetadataView base,
    CookingMetadataView target,
  ) {
    final deltas = <MetadataDelta>[];

    if (base.servings != target.servings) {
      deltas.add(
        MetadataDelta(
          field: 'servings',
          from: base.servings,
          to: target.servings,
        ),
      );
    }
    if (base.prepTimeMinutes != target.prepTimeMinutes) {
      deltas.add(
        MetadataDelta(
          field: 'prepTimeMinutes',
          from: base.prepTimeMinutes,
          to: target.prepTimeMinutes,
        ),
      );
    }
    if (base.cookTimeMinutes != target.cookTimeMinutes) {
      deltas.add(
        MetadataDelta(
          field: 'cookTimeMinutes',
          from: base.cookTimeMinutes,
          to: target.cookTimeMinutes,
        ),
      );
    }
    if (base.difficulty != target.difficulty) {
      deltas.add(
        MetadataDelta(
          field: 'difficulty',
          from: base.difficulty,
          to: target.difficulty,
        ),
      );
    }
    if (base.notes != target.notes) {
      deltas.add(
        MetadataDelta(field: 'notes', from: base.notes, to: target.notes),
      );
    }

    return deltas;
  }
}
