import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Brand SVG glyph that inherits size and color from the ambient [IconTheme],
/// so it reacts to selected/unselected states of navigation widgets.
class GgIcon extends StatelessWidget {
  const GgIcon(this.asset, {super.key, this.size, this.color});

  /// Asset path of a 24x24 stroke glyph (see `BrandAssets`).
  final String asset;

  /// Overrides the [IconTheme] size.
  final double? size;

  /// Overrides the [IconTheme] color.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);
    final resolvedSize = size ?? iconTheme.size ?? 24;
    final resolvedColor =
        color ?? iconTheme.color ?? Theme.of(context).colorScheme.onSurface;

    return SvgPicture.asset(
      asset,
      width: resolvedSize,
      height: resolvedSize,
      colorFilter: ColorFilter.mode(resolvedColor, BlendMode.srcIn),
    );
  }
}
