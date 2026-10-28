/// 4-point spacing scale (ADR-017 §7).
class GastroSpacing {
  const GastroSpacing({
    this.xxs = 2.0,
    this.xs = 4.0,
    this.sm = 8.0,
    this.md = 12.0,
    this.lg = 16.0,
    this.xl = 24.0,
    this.xxl = 32.0,
    this.xxxl = 48.0,
    this.huge = 64.0,
  });

  /// 2.0 dp
  final double xxs;

  /// 4.0 dp
  final double xs;

  /// 8.0 dp
  final double sm;

  /// 12.0 dp
  final double md;

  /// 16.0 dp
  final double lg;

  /// 24.0 dp
  final double xl;

  /// 32.0 dp
  final double xxl;

  /// 48.0 dp
  final double xxxl;

  /// 64.0 dp
  final double huge;

  static const GastroSpacing standard = GastroSpacing();

  // Static constants for convenient direct access without context
  static const double xxsValue = 2.0;
  static const double xsValue = 4.0;
  static const double smValue = 8.0;
  static const double mdValue = 12.0;
  static const double lgValue = 16.0;
  static const double xlValue = 24.0;
  static const double xxlValue = 32.0;
  static const double xxxlValue = 48.0;
  static const double hugeValue = 64.0;
}
