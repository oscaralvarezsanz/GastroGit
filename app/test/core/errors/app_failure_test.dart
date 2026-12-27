import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/errors/app_failure_l10n.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';

void main() {
  group('AppFailure & AppFailureL10n', () {
    late AppLocalizations l10nEn;
    late AppLocalizations l10nEs;

    setUpAll(() async {
      l10nEn = await AppLocalizations.delegate.load(const Locale('en'));
      l10nEs = await AppLocalizations.delegate.load(const Locale('es'));
    });

    test(
      'fromErrorCode maps all ADR-016 error codes to the correct subclass',
      () {
        expect(
          AppFailure.fromErrorCode(
            'VALIDATION_ERROR',
            fieldErrors: const [
              FieldErrorInfo(field: 'name', message: 'required'),
            ],
            detail: 'Validation failed',
          ),
          isA<ValidationFailure>().having(
            (f) => f.fieldErrors.first.field,
            'field',
            'name',
          ),
        );

        expect(
          AppFailure.fromErrorCode('AUTHENTICATION_FAILED'),
          isA<UnauthenticatedFailure>(),
        );

        expect(
          AppFailure.fromErrorCode('TOKEN_COMPROMISED'),
          isA<TokenCompromisedFailure>(),
        );

        expect(
          AppFailure.fromErrorCode('ACCESS_DENIED'),
          isA<ForbiddenFailure>(),
        );

        expect(
          AppFailure.fromErrorCode('RESOURCE_NOT_FOUND'),
          isA<NotFoundFailure>(),
        );

        expect(
          AppFailure.fromErrorCode('NON_FAST_FORWARD'),
          isA<NonFastForwardFailure>(),
        );

        expect(
          AppFailure.fromErrorCode(
            'RESOURCE_CONFLICT',
            detail: 'Duplicate slug',
          ),
          isA<ConflictFailure>().having(
            (f) => f.detail,
            'detail',
            'Duplicate slug',
          ),
        );

        expect(
          AppFailure.fromErrorCode(
            'RATE_LIMIT_EXCEEDED',
            retryAfter: const Duration(seconds: 30),
          ),
          isA<RateLimitedFailure>().having(
            (f) => f.retryAfter?.inSeconds,
            'retryAfter',
            30,
          ),
        );

        expect(
          AppFailure.fromErrorCode(
            'USER_MEDIA_QUOTA_EXCEEDED',
            detail: 'User quota exceeded',
          ),
          isA<MediaQuotaExceededFailure>().having(
            (f) => f.detail,
            'detail',
            'User quota exceeded',
          ),
        );

        expect(
          AppFailure.fromErrorCode(
            'MEDIA_STORAGE_QUOTA_EXCEEDED',
            detail: 'Storage quota exceeded',
          ),
          isA<MediaQuotaExceededFailure>().having(
            (f) => f.detail,
            'detail',
            'Storage quota exceeded',
          ),
        );

        expect(
          AppFailure.fromErrorCode(
            'INVALID_MEDIA_CONTENT',
            detail: 'Unsupported media type',
          ),
          isA<InvalidMediaFailure>().having(
            (f) => f.detail,
            'detail',
            'Unsupported media type',
          ),
        );

        expect(
          AppFailure.fromErrorCode(
            'MEDIA_ACCESS_DENIED',
            detail: 'Not your media',
          ),
          isA<ForbiddenFailure>().having(
            (f) => f.detail,
            'detail',
            'Not your media',
          ),
        );

        expect(
          AppFailure.fromErrorCode('MEDIA_NOT_FOUND', detail: 'Missing media'),
          isA<NotFoundFailure>().having(
            (f) => f.detail,
            'detail',
            'Missing media',
          ),
        );

        expect(
          AppFailure.fromErrorCode(
            'MEDIA_UNAVAILABLE',
            detail: 'Storage offline',
          ),
          isA<MediaUnavailableFailure>().having(
            (f) => f.detail,
            'detail',
            'Storage offline',
          ),
        );
      },
    );

    test(
      'unknown or null error codes map to UnknownFailure with preserved status',
      () {
        final unknown1 = AppFailure.fromErrorCode(
          'SOME_RANDOM_CODE',
          status: 500,
        );
        expect(
          unknown1,
          isA<UnknownFailure>().having((f) => f.status, 'status', 500),
        );

        final unknown2 = AppFailure.fromErrorCode(null, status: 502);
        expect(
          unknown2,
          isA<UnknownFailure>().having((f) => f.status, 'status', 502),
        );
      },
    );

    test('every AppFailure subclass has a non-empty message in en and es', () {
      final failures = <AppFailure>[
        const ValidationFailure([FieldErrorInfo(field: 'x', message: 'y')]),
        const UnauthenticatedFailure(),
        const TokenCompromisedFailure(),
        const ForbiddenFailure(),
        const NotFoundFailure(),
        const NonFastForwardFailure(),
        const ConflictFailure('conflict'),
        const RateLimitedFailure(Duration(seconds: 45)),
        const MediaQuotaExceededFailure(),
        const InvalidMediaFailure(),
        const MediaUnavailableFailure(),
        const NetworkFailure(),
        const UnknownFailure(status: 500),
      ];

      for (final failure in failures) {
        final msgEn = failure.message(l10nEn);
        final msgEs = failure.message(l10nEs);

        expect(msgEn, isNotEmpty, reason: '$failure en message was empty');
        expect(msgEs, isNotEmpty, reason: '$failure es message was empty');
      }
    });

    test('RateLimitedFailure includes formatted seconds in its message', () {
      const failure = RateLimitedFailure(Duration(seconds: 60));
      expect(failure.message(l10nEn), contains('60'));
      expect(failure.message(l10nEs), contains('60'));
    });

    test(
      'non-const AppFailure instances with identical details evaluate as equal',
      () {
        final detail = 'item-${100 + 23}';
        final failure1 = ConflictFailure(detail);
        final failure2 = ConflictFailure(detail);
        expect(failure1, equals(failure2));
        expect(failure1.hashCode, equals(failure2.hashCode));

        final notFoundDetail = 'not ${'found'}';
        final nf1 = NotFoundFailure(notFoundDetail);
        final nf2 = NotFoundFailure(notFoundDetail);
        expect(nf1, equals(nf2));
        expect(nf1.hashCode, equals(nf2.hashCode));

        final unauthDetail = 'session ${'timeout'}';
        final unauth1 = UnauthenticatedFailure(unauthDetail);
        final unauth2 = UnauthenticatedFailure(unauthDetail);
        expect(unauth1, equals(unauth2));
        expect(unauth1.hashCode, equals(unauth2.hashCode));
      },
    );
  });
}
