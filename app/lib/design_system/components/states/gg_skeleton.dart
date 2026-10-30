import 'package:flutter/material.dart';
import '../../theme/theme_context_ext.dart';

enum _SkeletonShape { box, circle }

/// Shimmer skeleton loading placeholder with reduce-motion support (ADR-017 §7).
class GgSkeleton extends StatefulWidget {
  const GgSkeleton.box({
    required double width,
    required double height,
    super.key,
    this.borderRadius,
  })  : width = width,
        height = height,
        shape = _SkeletonShape.box;

  const GgSkeleton.line({
    super.key,
    double? width,
    double height = 16.0,
    this.borderRadius,
  })  : width = width ?? double.infinity,
        height = height,
        shape = _SkeletonShape.box;

  const GgSkeleton.circle({
    required double size,
    super.key,
  })  : width = size,
        height = size,
        borderRadius = null,
        shape = _SkeletonShape.circle;

  final double width;
  final double height;
  final BorderRadius? borderRadius;
  final _SkeletonShape shape;

  @override
  State<GgSkeleton> createState() => _GgSkeletonState();
}

class _GgSkeletonState extends State<GgSkeleton> with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations) {
      _controller?.stop();
      _controller?.dispose();
      _controller = null;
    } else if (_controller == null) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1200),
      )..repeat();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final radius = context.tokens.radius;

    final baseColor = cs.surfaceContainerHighest;
    final highlightColor = cs.surface;

    final effectiveRadius = widget.shape == _SkeletonShape.circle
        ? null
        : (widget.borderRadius ?? BorderRadius.circular(radius.sm));

    if (_controller == null) {
      return ExcludeSemantics(
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: baseColor,
            borderRadius: effectiveRadius,
            shape: widget.shape == _SkeletonShape.circle
                ? BoxShape.circle
                : BoxShape.rectangle,
          ),
        ),
      );
    }

    return AnimatedBuilder(
      animation: _controller!,
      builder: (context, _) {
        final progress = _controller!.value;
        return ExcludeSemantics(
          child: Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              borderRadius: effectiveRadius,
              shape: widget.shape == _SkeletonShape.circle
                  ? BoxShape.circle
                  : BoxShape.rectangle,
              gradient: LinearGradient(
                begin: Alignment(-1.5 + (progress * 3.0), 0),
                end: Alignment(0.5 + (progress * 3.0), 0),
                colors: [
                  baseColor,
                  highlightColor,
                  baseColor,
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Helper container that wraps multiple skeleton items with a single accessible Loading announcement.
class GgSkeletonList extends StatelessWidget {
  const GgSkeletonList({
    required this.itemBuilder,
    super.key,
    this.count = 5,
    this.spacing,
  });

  /// Builder for each skeleton row or card.
  final IndexedWidgetBuilder itemBuilder;

  /// Number of skeleton items to generate.
  final int count;

  /// Spacing between items.
  final double? spacing;

  @override
  Widget build(BuildContext context) {
    final defaultSpacing = context.tokens.spacing.md;
    final effectiveSpacing = spacing ?? defaultSpacing;

    return Semantics(
      container: true,
      label: 'Loading',
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < count; i++) ...[
            if (i > 0) SizedBox(height: effectiveSpacing),
            itemBuilder(context, i),
          ],
        ],
      ),
    );
  }
}
