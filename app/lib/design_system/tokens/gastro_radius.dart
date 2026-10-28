import 'package:flutter/widgets.dart';

/// Corner radius scale and BorderRadius helpers (ADR-017 §7).
class GastroRadius {
  const GastroRadius({
    this.sm = 6.0,
    this.md = 12.0,
    this.lg = 20.0,
    this.pill = 999.0,
  });

  /// 6.0 dp — chips, input fields
  final double sm;

  /// 12.0 dp — cards, buttons, snackbars
  final double md;

  /// 20.0 dp — bottom sheets, dialogs
  final double lg;

  /// 999.0 dp — pills, tags
  final double pill;

  Radius get smRadius => Radius.circular(sm);
  Radius get mdRadius => Radius.circular(md);
  Radius get lgRadius => Radius.circular(lg);
  Radius get pillRadius => Radius.circular(pill);

  BorderRadius get smBorder => BorderRadius.all(smRadius);
  BorderRadius get mdBorder => BorderRadius.all(mdRadius);
  BorderRadius get lgBorder => BorderRadius.all(lgRadius);
  BorderRadius get pillBorder => BorderRadius.all(pillRadius);
  BorderRadius get lgTopBorder => BorderRadius.vertical(top: lgRadius);

  static const GastroRadius standard = GastroRadius();

  // Static constants & border helpers for direct access
  static const double smValue = 6.0;
  static const double mdValue = 12.0;
  static const double lgValue = 20.0;
  static const double pillValue = 999.0;

  static const Radius smRadiusVal = Radius.circular(smValue);
  static const Radius mdRadiusVal = Radius.circular(mdValue);
  static const Radius lgRadiusVal = Radius.circular(lgValue);
  static const Radius pillRadiusVal = Radius.circular(pillValue);

  static const BorderRadius smBorderVal = BorderRadius.all(smRadiusVal);
  static const BorderRadius mdBorderVal = BorderRadius.all(mdRadiusVal);
  static const BorderRadius lgBorderVal = BorderRadius.all(lgRadiusVal);
  static const BorderRadius pillBorderVal = BorderRadius.all(pillRadiusVal);
  static const BorderRadius lgTopBorderVal = BorderRadius.vertical(
    top: lgRadiusVal,
  );
}
