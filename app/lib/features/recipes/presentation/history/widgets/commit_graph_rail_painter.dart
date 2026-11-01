import 'package:flutter/material.dart';
import 'package:gastrogit/features/recipes/domain/graph/commit_graph_layout_models.dart';

/// Row-scoped [CustomPainter] that renders multi-lane git DAG connectors and commit nodes (ADR-013, ADR-017 §3).
///
/// Designed to be wrapped in a [RepaintBoundary] inside [ListView.builder] for 60 fps scrolling
/// over 1,000+ commits.
class CommitGraphRailPainter extends CustomPainter {
  const CommitGraphRailPainter({
    required this.rowLayout,
    required this.lanes,
    required this.nodeBackgroundColor,
    this.laneWidth = 18.0,
    this.strokeWidth = 2.5,
  });

  final GraphRowLayout rowLayout;
  final List<Color> lanes;
  final Color nodeBackgroundColor;
  final double laneWidth;
  final double strokeWidth;

  double _xForLane(int lane) => 12.0 + lane * laneWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (lanes.isEmpty) return;

    final centerY = size.height / 2;

    // 1. Paint all edge segments (pass-through, incoming, outgoing)
    final allEdges = [
      ...rowLayout.passThroughEdges,
      ...rowLayout.incomingEdges,
      ...rowLayout.outgoingEdges,
    ];

    for (final edge in allEdges) {
      final fromX = _xForLane(edge.fromLane);
      final toX = _xForLane(edge.toLane);
      final startY = edge.startsAtNode ? centerY : 0.0;
      final endY = edge.endsAtNode ? centerY : size.height;
      final color = lanes[edge.colorIndex % lanes.length];

      final paint = Paint()
        ..color = color
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      if (fromX == toX) {
        // Straight vertical line
        canvas.drawLine(Offset(fromX, startY), Offset(toX, endY), paint);
      } else {
        // Smooth cubic Bézier S-curve connecting different lanes
        final midY = (startY + endY) / 2;
        final path = Path()
          ..moveTo(fromX, startY)
          ..cubicTo(fromX, midY, toX, midY, toX, endY);
        canvas.drawPath(path, paint);
      }
    }

    // 2. Paint commit node
    final nodeX = _xForLane(rowLayout.nodeLane);
    final nodeCenter = Offset(nodeX, centerY);
    final nodeColor = lanes[rowLayout.nodeColorIndex % lanes.length];

    final bgPaint = Paint()
      ..color = nodeBackgroundColor
      ..style = PaintingStyle.fill;

    final nodePaint = Paint()
      ..color = nodeColor
      ..isAntiAlias = true;

    switch (rowLayout.nodeType) {
      case GraphNodeType.head:
        // Clear background
        canvas.drawCircle(nodeCenter, 7.0, bgPaint);
        // Outer stroke ring (r = 7.0)
        canvas.drawCircle(
          nodeCenter,
          7.0,
          nodePaint
            ..style = PaintingStyle.stroke
            ..strokeWidth = strokeWidth,
        );
        // Inner filled dot (r = 3.5)
        canvas.drawCircle(
          nodeCenter,
          3.5,
          nodePaint..style = PaintingStyle.fill,
        );
        break;

      case GraphNodeType.merge:
        // Clear background
        canvas.drawCircle(nodeCenter, 6.5, bgPaint);
        // Outer ring (r = 6.0)
        canvas.drawCircle(
          nodeCenter,
          6.0,
          nodePaint
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0,
        );
        // Inner ring (r = 3.5)
        canvas.drawCircle(
          nodeCenter,
          3.5,
          nodePaint
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
        break;

      case GraphNodeType.root:
        // Clear background
        canvas.drawCircle(nodeCenter, 6.0, bgPaint);
        // Outer filled dot
        canvas.drawCircle(
          nodeCenter,
          6.0,
          nodePaint..style = PaintingStyle.fill,
        );
        // Inner dot
        canvas.drawCircle(nodeCenter, 2.0, bgPaint);
        break;

      case GraphNodeType.normal:
        // Clear background
        canvas.drawCircle(nodeCenter, 6.0, bgPaint);
        // Solid circle (r = 5.5)
        canvas.drawCircle(
          nodeCenter,
          5.5,
          nodePaint..style = PaintingStyle.fill,
        );
        break;
    }
  }

  @override
  bool shouldRepaint(covariant CommitGraphRailPainter oldDelegate) {
    return oldDelegate.rowLayout != rowLayout ||
        oldDelegate.lanes != lanes ||
        oldDelegate.nodeBackgroundColor != nodeBackgroundColor ||
        oldDelegate.laneWidth != laneWidth ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
