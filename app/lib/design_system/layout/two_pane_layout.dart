import 'package:flutter/material.dart';
import 'package:gastrogit/design_system/tokens/gastro_breakpoints.dart';

/// Responsive master-detail split layout (ADR-017 §7, ADR-018 §7).
///
/// On [WindowSize.compact] and [WindowSize.medium], renders [secondary] if provided,
/// otherwise [primary].
///
/// On [WindowSize.expanded], renders a two-pane row with [primary] sized to [primaryWidth],
/// separated by a 1-pixel `outlineVariant` vertical divider, and [secondary] (or [emptySecondary])
/// expanding to fill remaining width.
class TwoPaneLayout extends StatelessWidget {
  const TwoPaneLayout({
    super.key,
    required this.primary,
    this.secondary,
    this.primaryWidth = 380.0,
    this.emptySecondary,
  });

  final Widget primary;
  final Widget? secondary;
  final double primaryWidth;
  final Widget? emptySecondary;

  @override
  Widget build(BuildContext context) {
    final windowSize = WindowSize.of(context);
    final theme = Theme.of(context);

    if (windowSize != WindowSize.expanded) {
      return secondary ?? primary;
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: primaryWidth,
          child: primary,
        ),
        VerticalDivider(
          width: 1,
          thickness: 1,
          color: theme.colorScheme.outlineVariant,
        ),
        Expanded(
          child: secondary ?? emptySecondary ?? const SizedBox.shrink(),
        ),
      ],
    );
  }
}
