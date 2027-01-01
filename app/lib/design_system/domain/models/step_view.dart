import 'package:freezed_annotation/freezed_annotation.dart';
import 'media_ref_view.dart';
import 'temperature_view.dart';

part 'step_view.freezed.dart';

/// Immutable presentation model for a cooking step (ADR-008).
@freezed
class StepView with _$StepView {
  const factory StepView({
    required String id,
    required int number,
    required String instruction,
    int? durationSeconds,
    TemperatureView? temperature,
    MediaRefView? photo,
  }) = _StepView;
}
