import 'package:flutter/material.dart';
import 'package:gastrogit/design_system/design_system.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(
  name: 'Lane Colors',
  type: LaneColorsView,
  path: '[Tokens]',
)
Widget laneColorsUseCase(BuildContext context) {
  return const LaneColorsView();
}

class LaneColorsView extends StatelessWidget {
  const LaneColorsView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final bg = theme.scaffoldBackgroundColor;
    final lanes = context.tokens.lanes;
    final spacing = context.tokens.spacing;
    final radius = context.tokens.radius;

    final laneDetails = [
      ('Lane 0 — Tomato', 'Initial main branch (e.g. main/master)'),
      ('Lane 1 — Basil', 'First fork or feature branch (e.g. feat/add-garlic)'),
      ('Lane 2 — Saffron', 'Secondary variant branch (e.g. exp/vegan)'),
      ('Lane 3 — Plum', 'Tertiary variant branch'),
      ('Lane 4 — Ocean', 'Quaternary branch'),
      ('Lane 5 — Paprika', 'Quinary branch (cycles after lane 5)'),
    ];

    return Scaffold(
      backgroundColor: bg,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Branch Lane Colors (ADR-017 §2)',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: spacing.xs),
            Text(
              '6 distinct kitchen-themed colors used for multi-lane Git graph visualisations and recipe branching.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
            SizedBox(height: spacing.lg),
            for (var i = 0; i < lanes.length; i++)
              Container(
                margin: EdgeInsets.only(bottom: spacing.md),
                padding: EdgeInsets.all(spacing.md),
                decoration: BoxDecoration(
                  color: cs.surface,
                  borderRadius: BorderRadius.circular(radius.md),
                  border: Border.all(color: cs.outlineVariant),
                ),
                child: Row(
                  children: [
                    CustomPaint(
                      size: const Size(80, 40),
                      painter: _BranchLinePainter(laneColor: lanes[i]),
                    ),
                    SizedBox(width: spacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            laneDetails[i].$1,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: spacing.xxs),
                          Text(
                            laneDetails[i].$2,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      _colorToHex(lanes[i]),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontFamily: GastroTypography.fontFamilyJetBrainsMono,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  static String _colorToHex(Color color) {
    final r = (color.r * 255).round().toRadixString(16).padLeft(2, '0');
    final g = (color.g * 255).round().toRadixString(16).padLeft(2, '0');
    final b = (color.b * 255).round().toRadixString(16).padLeft(2, '0');
    return '#${r.toUpperCase()}${g.toUpperCase()}${b.toUpperCase()}';
  }
}

class _BranchLinePainter extends CustomPainter {
  const _BranchLinePainter({required this.laneColor});

  final Color laneColor;

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = laneColor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final nodePaint = Paint()
      ..color = laneColor
      ..style = PaintingStyle.fill;

    final ringPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final y = size.height / 2;
    canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    canvas.drawCircle(Offset(size.width / 2, y), 7, nodePaint);
    canvas.drawCircle(Offset(size.width / 2, y), 7, ringPaint);
  }

  @override
  bool shouldRepaint(covariant _BranchLinePainter oldDelegate) =>
      oldDelegate.laneColor != laneColor;
}
