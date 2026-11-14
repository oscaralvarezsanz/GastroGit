import 'package:flutter/material.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';

/// Circular floating pill container for top-level navigation and actions.
class GgFloatingPill extends StatelessWidget {
  const GgFloatingPill({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surfaceContainer.withValues(alpha: 0.92),
        shape: BoxShape.circle,
        border: Border.all(color: cs.outlineVariant),
      ),
      child: child,
    );
  }
}

/// Circular floating icon button preserving a minimum 48x48 tap target.
class GgFloatingIconButton extends StatelessWidget {
  const GgFloatingIconButton({
    required this.icon,
    required this.onPressed,
    this.tooltip,
    super.key,
  });

  final Widget icon;
  final VoidCallback? onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return GgFloatingPill(
      child: IconButton(
        icon: icon,
        tooltip: tooltip,
        onPressed: onPressed,
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      ),
    );
  }
}

/// AppBar-less top bar rendering floating circular pills inside [SafeArea].
class GgFloatingTopBar extends StatelessWidget {
  const GgFloatingTopBar({
    this.onBack,
    this.showBack = true,
    this.title,
    this.trailing,
    super.key,
  });

  final VoidCallback? onBack;
  final bool showBack;
  final Widget? title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          GastroSpacing.mdValue,
          GastroSpacing.xsValue,
          GastroSpacing.mdValue,
          GastroSpacing.xsValue,
        ),
        child: Row(
          children: [
            if (showBack)
              GgFloatingPill(
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: BackButton(onPressed: onBack),
                ),
              ),
            if (title != null) ...[
              if (showBack) const SizedBox(width: GastroSpacing.smValue),
              Expanded(
                child: DefaultTextStyle.merge(
                  style: Theme.of(context).textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  child: title!,
                ),
              ),
            ] else
              const Spacer(),
            if (trailing != null) ...[
              const SizedBox(width: GastroSpacing.smValue),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}
