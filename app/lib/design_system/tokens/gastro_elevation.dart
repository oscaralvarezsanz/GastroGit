import 'package:flutter/widgets.dart';

/// Elevation box shadow lists for light and dark palettes (ADR-017 §7).
abstract final class GastroElevation {
  /// Level 0: Flat (0 dp)
  static const List<BoxShadow> level0 = <BoxShadow>[];

  /// Level 1: Light (Ink 8% blur 8 y 2)
  static const List<BoxShadow> lightLevel1 = <BoxShadow>[
    BoxShadow(color: Color(0x141F1B16), blurRadius: 8, offset: Offset(0, 2)),
  ];

  /// Level 2: Light (Ink 12% blur 24 y 8)
  static const List<BoxShadow> lightLevel2 = <BoxShadow>[
    BoxShadow(color: Color(0x1F1F1B16), blurRadius: 24, offset: Offset(0, 8)),
  ];

  /// Level 1: Dark (Black 35% blur 8 y 2)
  static const List<BoxShadow> darkLevel1 = <BoxShadow>[
    BoxShadow(color: Color(0x59000000), blurRadius: 8, offset: Offset(0, 2)),
  ];

  /// Level 2: Dark (Black 50% blur 24 y 8)
  static const List<BoxShadow> darkLevel2 = <BoxShadow>[
    BoxShadow(color: Color(0x80000000), blurRadius: 24, offset: Offset(0, 8)),
  ];
}
