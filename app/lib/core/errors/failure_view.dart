import 'package:flutter/material.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/errors/app_failure_l10n.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/design_system/components/illustrations/gg_illustration.dart';
import 'package:gastrogit/design_system/components/states/gg_error_state.dart';

extension AppFailureViewExt on AppFailure {
  /// Converts an [AppFailure] to a styled, localized [GgErrorState] component (ADR-017 §7 & ADR-018 §4).
  GgErrorState toErrorState({
    required BuildContext context,
    VoidCallback? onRetry,
    VoidCallback? onBack,
    bool compact = false,
  }) {
    final l10n = context.l10n;

    return switch (this) {
      NotFoundFailure(:final detail) => GgErrorState(
          title: l10n.errorNotFound,
          message: detail ?? l10n.errorNotFound,
          illustration: GgIllustrationType.notFound,
          onRetry: onRetry,
          onBack: onBack,
          compact: compact,
        ),
      NetworkFailure(:final detail) => GgErrorState(
          title: l10n.errorNetwork,
          message: detail ?? l10n.errorNetwork,
          illustration: GgIllustrationType.offline,
          onRetry: onRetry,
          onBack: onBack,
          compact: compact,
        ),
      ValidationFailure(:final fieldErrors, :final detail) => GgErrorState(
          title: l10n.errorValidation,
          message: fieldErrors.isNotEmpty
              ? fieldErrors
                  .map((e) => '${_capitalize(e.field)}: ${e.message}')
                  .join('\n')
              : (detail ?? l10n.errorValidation),
          illustration: GgIllustrationType.error,
          onRetry: onRetry,
          onBack: onBack,
          compact: compact,
        ),
      _ => GgErrorState(
          title: l10n.errorGeneric,
          message: detail ?? message(l10n),
          illustration: GgIllustrationType.error,
          onRetry: onRetry,
          onBack: onBack,
          compact: compact,
        ),
    };
  }

  static String _capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
}
