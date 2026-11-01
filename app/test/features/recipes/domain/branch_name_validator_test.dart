import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations_en.dart';
import 'package:gastrogit/features/recipes/domain/branch_name_validator.dart';

void main() {
  group('BranchNameValidator (ADR-012, ADR-019 §6)', () {
    test('accepts valid branch names', () {
      expect(BranchNameValidator.validate('main'), isNull);
      expect(BranchNameValidator.validate('exp/more-pepper'), isNull);
      expect(BranchNameValidator.validate('exp/grana-padano-40'), isNull);
      expect(BranchNameValidator.validate('v1/test-2'), isNull);
      expect(BranchNameValidator.validate('a'), isNull);
      expect(
        BranchNameValidator.validate('feature/deep/nested/branch-1'),
        isNull,
      );

      expect(BranchNameValidator.isValid('main'), isTrue);
      expect(BranchNameValidator.isValid('exp/more-pepper'), isTrue);
    });

    test('validates empty inputs', () {
      expect(
        BranchNameValidator.validate(''),
        equals(BranchValidationError.empty),
      );
      expect(
        BranchNameValidator.validate('   '),
        equals(BranchValidationError.empty),
      );
    });

    test('validates strings exceeding 50 characters', () {
      final longBranch = 'a' * 51;
      expect(
        BranchNameValidator.validate(longBranch),
        equals(BranchValidationError.tooLong),
      );
    });

    test('rejects reserved "head" case-insensitively', () {
      expect(
        BranchNameValidator.validate('head'),
        equals(BranchValidationError.reservedHead),
      );
      expect(
        BranchNameValidator.validate('HEAD'),
        equals(BranchValidationError.reservedHead),
      );
      expect(
        BranchNameValidator.validate('Head'),
        equals(BranchValidationError.reservedHead),
      );
    });

    test('rejects invalid formats', () {
      expect(
        BranchNameValidator.validate('/main'),
        equals(BranchValidationError.invalidFormat),
      );
      expect(
        BranchNameValidator.validate('main/'),
        equals(BranchValidationError.invalidFormat),
      );
      expect(
        BranchNameValidator.validate('exp//pepper'),
        equals(BranchValidationError.invalidFormat),
      );
      expect(
        BranchNameValidator.validate('exp/Pepper'),
        equals(BranchValidationError.invalidFormat),
      );
      expect(
        BranchNameValidator.validate('exp/more_pepper'),
        equals(BranchValidationError.invalidFormat),
      );
      expect(
        BranchNameValidator.validate('exp/pepper-'),
        equals(BranchValidationError.invalidFormat),
      );
      expect(
        BranchNameValidator.validate('-exp/pepper'),
        equals(BranchValidationError.invalidFormat),
      );
      expect(
        BranchNameValidator.validate('exp/pepper.test'),
        equals(BranchValidationError.invalidFormat),
      );
    });

    test('returns correct localized error message', () {
      final l10n = AppLocalizationsEn();

      expect(
        BranchNameValidator.getErrorMessage(BranchValidationError.empty, l10n),
        equals(l10n.validationBranchEmpty),
      );
      expect(
        BranchNameValidator.getErrorMessage(
          BranchValidationError.tooLong,
          l10n,
        ),
        equals(l10n.validationBranchTooLong),
      );
      expect(
        BranchNameValidator.getErrorMessage(
          BranchValidationError.reservedHead,
          l10n,
        ),
        equals(l10n.validationBranchReservedHead),
      );
      expect(
        BranchNameValidator.getErrorMessage(
          BranchValidationError.invalidFormat,
          l10n,
        ),
        equals(l10n.validationBranchInvalidFormat),
      );
      expect(BranchNameValidator.getErrorMessage(null, l10n), isNull);
    });
  });
}
