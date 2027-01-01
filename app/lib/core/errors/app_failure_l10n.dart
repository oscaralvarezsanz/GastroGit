import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';

/// Extension providing localised user-facing messages for [AppFailure].
extension AppFailureL10nX on AppFailure {
  /// Localised message for presentation in UI/dialogs/snackbars.
  String message(AppLocalizations l10n) {
    return switch (this) {
      ValidationFailure() => l10n.errorValidation,
      UnauthenticatedFailure() => l10n.errorUnauthenticated,
      TokenCompromisedFailure() => l10n.errorTokenCompromised,
      ForbiddenFailure() => l10n.errorForbidden,
      NotFoundFailure() => l10n.errorNotFound,
      NonFastForwardFailure() => l10n.errorNonFastForward,
      ConflictFailure() => l10n.errorConflict,
      RateLimitedFailure(:final retryAfter) => l10n.errorRateLimited(
        retryAfter?.inSeconds ?? 0,
      ),
      MediaQuotaExceededFailure() => l10n.errorMediaQuotaExceeded,
      InvalidMediaFailure() => l10n.errorInvalidMedia,
      MediaUnavailableFailure() => l10n.errorMediaUnavailable,
      NetworkFailure() => l10n.errorNetwork,
      UnknownFailure() => l10n.errorGeneric,
    };
  }
}
