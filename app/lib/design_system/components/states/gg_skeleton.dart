import 'package:flutter/material.dart';
import '../../theme/theme_context_ext.dart';

/// Supported shape types for [GgSkeleton].
enum GgSkeletonShape { box, circle }

/// Shimmer skeleton loading placeholder with reduce-motion support (ADR-017 §7).
class GgSkeleton extends StatefulWidget {
  const GgSkeleton.box({
    required this.width,
    required this.height,
    super.key,
    this.borderRadius,
  }) : shape = GgSkeletonShape.box;

  const GgSkeleton.line({
    super.key,
    this.width = double.infinity,
    this.height = 16.0,
    this.borderRadius,
  }) : shape = GgSkeletonShape.box;

  const GgSkeleton.circle({required double size, super.key})
    : width = size,
      height = size,
      borderRadius = null,
      shape = GgSkeletonShape.circle;

  final double width;
  final double height;
  final BorderRadius? borderRadius;
  final GgSkeletonShape shape;

  @override
  State<GgSkeleton> createState() => _GgSkeletonState();
}

class _GgSkeletonState extends State<GgSkeleton>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations) {
      _controller?.stop();
      _controller?.dispose();
      _controller = null;
    } else {
      _controller ??= AnimationController(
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
    final baseColor = cs.surfaceContainerHighest;
    final highlightColor = cs.surfaceContainerLow;

    final radius =
        widget.borderRadius ??
        (widget.shape == GgSkeletonShape.circle
            ? null
            : BorderRadius.circular(context.tokens.radius.sm));

    final decoration = BoxDecoration(
      color: baseColor,
      borderRadius: radius,
      shape: widget.shape == GgSkeletonShape.circle
          ? BoxShape.circle
          : BoxShape.rectangle,
    );

    if (_controller == null) {
      return SizedBox(
        width: widget.width,
        height: widget.height,
        child: DecoratedBox(decoration: decoration),
      );
    }

    return AnimatedBuilder(
      animation: _controller!,
      builder: (context, child) {
        final gradient = LinearGradient(
          begin: const Alignment(-2.0, -0.5),
          end: const Alignment(2.0, 0.5),
          stops: [
            (_controller!.value - 0.3).clamp(0.0, 1.0),
            _controller!.value.clamp(0.0, 1.0),
            (_controller!.value + 0.3).clamp(0.0, 1.0),
          ],
          colors: [baseColor, highlightColor, baseColor],
        );

        return SizedBox(
          width: widget.width,
          height: widget.height,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: radius,
              shape: widget.shape == GgSkeletonShape.circle
                  ? BoxShape.circle
                  : BoxShape.rectangle,
            ),
          ),
        );
      },
    );
  }
}

/// Helper container to render a list of skeletons wrapped in a single loading semantics node.
class GgSkeletonList extends StatelessWidget {
  const GgSkeletonList({
    required this.count,
    required this.itemBuilder,
    super.key,
  });

  final int count;
  final NullableIndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading',
      child: ExcludeSemantics(
        child: ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: count,
          itemBuilder: itemBuilder,
        ),
      ),
    );
  }
}
