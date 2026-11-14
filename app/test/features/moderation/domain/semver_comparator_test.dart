import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/features/moderation/domain/semver_comparator.dart';

void main() {
  group('SemverComparator', () {
    test('treats build metadata as equal base version', () {
      expect(SemverComparator.isLowerThan('0.0.1+1', '0.0.1'), isFalse);
    });

    test('returns true when current is lower than minimum', () {
      expect(SemverComparator.isLowerThan('0.9.9', '1.0.0'), isTrue);
      expect(SemverComparator.isLowerThan('v0.9.9+12', '1.0.0'), isTrue);
      expect(SemverComparator.isLowerThan('1.2.3', '1.3.0'), isTrue);
      expect(SemverComparator.isLowerThan('1.2.3', '1.2.4'), isTrue);
    });

    test('returns false when current is equal or greater than minimum', () {
      expect(SemverComparator.isLowerThan('1.2.0', '1.1.9'), isFalse);
      expect(SemverComparator.isLowerThan('1.0.0', '1.0.0'), isFalse);
      expect(SemverComparator.isLowerThan('2.0.0', '1.9.9'), isFalse);
    });

    test('fails safe to false for malformed versions', () {
      expect(SemverComparator.isLowerThan('invalid', '1.0.0'), isFalse);
      expect(SemverComparator.isLowerThan('1.0', '1.0.0'), isFalse);
      expect(SemverComparator.isLowerThan('1.0.0', 'bad'), isFalse);
    });
  });
}
