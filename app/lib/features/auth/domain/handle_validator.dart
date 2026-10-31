import 'package:gastrogit/core/routing/app_routes.dart';

/// Pure domain validator implementing ADR-014 rules for user handles, display names, and passwords.
abstract final class HandleValidator {
  static final RegExp _handleRegex = RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$');

  /// Normalizes a handle by trimming leading/trailing whitespace and converting to lowercase.
  static String normalize(String raw) => raw.trim().toLowerCase();

  /// Validates a chef handle against ADR-014 rules.
  ///
  /// Returns `null` if valid, or an error description string if invalid.
  static String? validate(String? handle) {
    if (handle == null || handle.trim().isEmpty) {
      return 'Handle is required';
    }

    final normalized = normalize(handle);

    if (normalized.length < 3) {
      return 'Handle must be at least 3 characters';
    }

    if (normalized.length > 30) {
      return 'Handle must be at most 30 characters';
    }

    if (AppRoutes.isReservedHandle(normalized)) {
      return 'This handle is reserved';
    }

    if (!_handleRegex.hasMatch(normalized)) {
      return 'Only lowercase letters, numbers, and single non-consecutive hyphens allowed';
    }

    return null;
  }

  /// Returns true if [handle] satisfies all ADR-014 validation rules.
  static bool isValid(String? handle) => validate(handle) == null;

  /// Validates optional display name (`1..80` chars when non-empty).
  static String? validateDisplayName(String? name) {
    if (name == null || name.trim().isEmpty) {
      return null;
    }
    final trimmed = name.trim();
    if (trimmed.length > 80) {
      return 'Display name must be at most 80 characters';
    }
    return null;
  }

  /// Validates user password (`8..128` chars).
  static String? validatePassword(String? password) {
    if (password == null || password.isEmpty) {
      return 'Password is required';
    }
    if (password.length < 8) {
      return 'Password must be at least 8 characters';
    }
    if (password.length > 128) {
      return 'Password must be at most 128 characters';
    }
    return null;
  }
}
