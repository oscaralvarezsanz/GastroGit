import 'package:freezed_annotation/freezed_annotation.dart';

part 'chef_profile.freezed.dart';

/// Immutable domain model for a chef's profile (ADR-014, ADR-019).
@freezed
class ChefProfile with _$ChefProfile {
  const factory ChefProfile({
    required String id,
    required String handle,
    String? displayName,
    String? email,
    required DateTime createdAt,
  }) = _ChefProfile;
}
