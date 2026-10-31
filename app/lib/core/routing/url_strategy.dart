import 'package:gastrogit/core/routing/url_strategy_stub.dart'
    if (dart.library.js_interop) 'package:gastrogit/core/routing/url_strategy_web.dart'
    as impl;

/// Configures HTML5 path URL strategy on web environments without pound '#' hash fragments.
void configureAppUrlStrategy() {
  impl.configureUrlStrategy();
}
