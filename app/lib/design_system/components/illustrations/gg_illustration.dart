import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../brand_assets.dart';

/// Semantic illustration types mapping to brand SVG assets (ADR-017 §6).
enum GgIllustrationType {
  welcome,
  emptyRecipes,
  emptySearch,
  offline,
  error,
  notFound;

  /// The asset path declared in [BrandAssets].
  String get assetPath {
    return switch (this) {
      GgIllustrationType.welcome => BrandAssets.illustrationWelcome,
      GgIllustrationType.emptyRecipes => BrandAssets.illustrationEmptyRecipes,
      GgIllustrationType.emptySearch => BrandAssets.illustrationEmptySearch,
      GgIllustrationType.offline => BrandAssets.illustrationOffline,
      GgIllustrationType.error => BrandAssets.illustrationError,
      GgIllustrationType.notFound => BrandAssets.illustrationNotFound,
    };
  }
}

/// Brand illustration widget displaying line SVGs tinted with [color] or [ColorScheme.onSurface].
class GgIllustration extends StatelessWidget {
  const GgIllustration({
    required this.type,
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.color,
  });

  /// The type of illustration to display.
  final GgIllustrationType type;

  /// Optional width constraint.
  final double? width;

  /// Optional height constraint.
  final double? height;

  /// How to inscribe the illustration into the space allocated during layout.
  final BoxFit fit;

  /// Color tint applied to the SVG lines (defaults to `Theme.of(context).colorScheme.onSurface`).
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? Theme.of(context).colorScheme.onSurface;

    return SvgPicture.asset(
      type.assetPath,
      width: width,
      height: height,
      fit: fit,
      colorFilter: ColorFilter.mode(effectiveColor, BlendMode.srcIn),
    );
  }
}
