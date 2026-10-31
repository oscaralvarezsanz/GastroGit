import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/routing/url_strategy.dart';

void main() {
  test(
    'configureAppUrlStrategy executes without throwing on non-web platforms',
    () {
      expect(configureAppUrlStrategy, returnsNormally);
    },
  );
}
