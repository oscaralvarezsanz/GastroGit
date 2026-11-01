import 'package:gastrogit/core/l10n/gen/app_localizations.dart';

/// Validation error categories for branch references (ADR-012, ADR-019 §6).
enum BranchValidationError {
  /// Input was empty or only whitespace.
  empty,

  /// Input exceeded 50 characters.
  tooLong,

  /// "HEAD" is a Git reserved keyword and cannot be used as a branch name.
  reservedHead,

  /// Input violated the ADR-012 hierarchical branch regex.
  invalidFormat,
}

/// Pure validator enforcing ADR-012 branch naming invariants.
abstract final class BranchNameValidator {
  static const int minLength = 1;
  static const int maxLength = 50;

  static final RegExp _pattern = RegExp(
    r'^[a-z0-9]+(-[a-z0-9]+)*(/[a-z0-9]+(-[a-z0-9]+)*)*$',
  );

  /// Validates [rawBranchId] against ADR-012 naming rules.
  ///
  /// Returns `null` if valid, or a typed [BranchValidationError] describing the failure.
  static BranchValidationError? validate(String rawBranchId) {
    final trimmed = rawBranchId.trim();

    if (trimmed.isEmpty) {
      return BranchValidationError.empty;
    }

    if (trimmed.length > maxLength) {
      return BranchValidationError.tooLong;
    }

    if (trimmed.toLowerCase() == 'head') {
      return BranchValidationError.reservedHead;
    }

    if (!_pattern.hasMatch(trimmed)) {
      return BranchValidationError.invalidFormat;
    }

    return null;
  }

  /// Convenience boolean check whether [rawBranchId] is a valid branch name.
  static bool isValid(String rawBranchId) => validate(rawBranchId) == null;

  /// Resolves a localized error message for a [BranchValidationError].
  static String? getErrorMessage(
    BranchValidationError? error,
    AppLocalizations l10n,
  ) {
    return switch (error) {
      BranchValidationError.empty => l10n.validationBranchEmpty,
      BranchValidationError.tooLong => l10n.validationBranchTooLong,
      BranchValidationError.reservedHead => l10n.validationBranchReservedHead,
      BranchValidationError.invalidFormat => l10n.validationBranchInvalidFormat,
      null => null,
    };
  }
}
