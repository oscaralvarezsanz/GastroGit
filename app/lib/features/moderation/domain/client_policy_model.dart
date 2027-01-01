import 'package:freezed_annotation/freezed_annotation.dart';

part 'client_policy_model.freezed.dart';

/// Domain representation of the backend client version compatibility policy.
@freezed
class ClientPolicyModel with _$ClientPolicyModel {
  const factory ClientPolicyModel({
    required String apiVersion,
    required String minSupportedAppVersion,
    required String latestAppVersion,
    @Default(false) bool mediaEnabled,
  }) = _ClientPolicyModel;
}

/// Compatibility state evaluated by `ClientPolicyController`.
@freezed
sealed class ClientCompatibilityState with _$ClientCompatibilityState {
  /// The running client version satisfies the backend minimum version (or check failed open).
  const factory ClientCompatibilityState.compatible() = ClientCompatible;

  /// The running client version is older than [minVersion] and must be upgraded.
  const factory ClientCompatibilityState.updateRequired({
    required String currentVersion,
    required String minVersion,
    required String latestVersion,
  }) = ClientUpdateRequired;
}
