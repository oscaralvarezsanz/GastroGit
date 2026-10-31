import 'package:flutter/material.dart';
import 'package:gastrogit/design_system/tokens/gastro_breakpoints.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';

/// Centers child content and constrains its maximum width to [maxWidth] (defaults to 1200 dp)
/// with responsive horizontal padding.
class MaxWidthBox extends StatelessWidget {
  const MaxWidthBox({
    super.key,
    required this.child,
    this.maxWidth = GastroBreakpoints.maxContentWidth,
    this.padding,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final effectivePadding = padding ??
        const EdgeInsets.symmetric(horizontal: GastroSpacing.lgValue);

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: effectivePadding,
          child: child,
        ),
      ),
    );
  }
}
