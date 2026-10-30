import 'package:freezed_annotation/freezed_annotation.dart';

part 'quantity_view.freezed.dart';

/// Immutable presentation model for ingredient quantities (ADR-006).
@freezed
class QuantityView with _$QuantityView {
  const factory QuantityView({
    double? amount,
    required String unitCode,
  }) = _QuantityView;
}
