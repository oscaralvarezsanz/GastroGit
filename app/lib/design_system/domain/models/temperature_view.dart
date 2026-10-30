import 'package:freezed_annotation/freezed_annotation.dart';

part 'temperature_view.freezed.dart';

/// Supported temperature display units (ADR-008).
enum TemperatureUnitView { c, f }

/// Immutable presentation model for cooking temperatures (ADR-008).
@freezed
class TemperatureView with _$TemperatureView {
  const factory TemperatureView({
    required int degrees,
    required TemperatureUnitView unit,
  }) = _TemperatureView;
}
