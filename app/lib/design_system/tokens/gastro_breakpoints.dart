import 'package:flutter/widgets.dart';

/// Responsive window size classes (ADR-017 §7).
enum WindowSize {
  /// Width < 600 dp (handsets)
  compact,

  /// 600 dp <= Width < 1024 dp (tablets, folded foldables)
  medium,

  /// Width >= 1024 dp (desktops, large tablets)
  expanded;

  /// Resolves [WindowSize] from a width in dp.
  static WindowSize fromWidth(double width) {
    if (width < 600) {
      return WindowSize.compact;
    } else if (width < 1024) {
      return WindowSize.medium;
    } else {
      return WindowSize.expanded;
    }
  }

  /// Resolves [WindowSize] from the current [BuildContext].
  static WindowSize of(BuildContext context) {
    return fromWidth(MediaQuery.sizeOf(context).width);
  }
}

/// Breakpoint constants (ADR-017 §7).
abstract final class GastroBreakpoints {
  static const double compactMax = 599.0;
  static const double mediumMin = 600.0;
  static const double mediumMax = 1023.0;
  static const double expandedMin = 1024.0;

  /// Maximum readable content width for desktop/wide views (1200 dp).
  static const double maxContentWidth = 1200.0;
}
