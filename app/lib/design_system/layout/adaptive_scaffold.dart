import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gastrogit/design_system/brand_assets.dart';
import 'package:gastrogit/design_system/layout/max_width_box.dart';
import 'package:gastrogit/design_system/tokens/gastro_breakpoints.dart';
import 'package:gastrogit/design_system/tokens/gastro_motion.dart';
import 'package:gastrogit/design_system/tokens/gastro_radius.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';

/// Value object representing a primary top-level destination in [AdaptiveScaffold].
class AdaptiveScaffoldDestination {
  const AdaptiveScaffoldDestination({
    required this.label,
    required this.icon,
    this.selectedIcon,
  });

  final String label;
  final Widget icon;
  final Widget? selectedIcon;
}

class _SwitchTabIntent extends Intent {
  const _SwitchTabIntent(this.index);
  final int index;
}

/// Responsive shell scaffold adapting between bottom navigation bar, collapsed rail,
/// and extended rail with brand wordmark and fork graph symbol (ADR-017 §7, ADR-018 §7).
///
/// Features:
/// - Breakpoint-aware layout (compact, medium, expanded).
/// - Keyboard shortcuts `Alt+1`, `Alt+2`, `Alt+3` to switch top-level tabs on desktop/web.
/// - Supports custom [bodyWrapper] (e.g. for environment ribbons and offline banners).
class AdaptiveScaffold extends StatelessWidget {
  const AdaptiveScaffold({
    super.key,
    required this.currentIndex,
    required this.onDestinationSelected,
    required this.destinations,
    required this.body,
    this.bodyWrapper,
  });

  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<AdaptiveScaffoldDestination> destinations;
  final Widget body;

  /// Optional wrapper for body content (e.g. environment badge or offline banner hosts).
  final Widget Function(BuildContext context, Widget child)? bodyWrapper;

  @override
  Widget build(BuildContext context) {
    final windowSize = WindowSize.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final effectiveContent = bodyWrapper != null
        ? bodyWrapper!(context, body)
        : body;

    Widget scaffold;
    switch (windowSize) {
      case WindowSize.compact:
        scaffold = Scaffold(
          body: effectiveContent,
          bottomNavigationBar: _CompactNavigationBar(
            currentIndex: currentIndex,
            onDestinationSelected: onDestinationSelected,
            destinations: destinations,
          ),
        );
      case WindowSize.medium:
        scaffold = Scaffold(
          body: Row(
            children: [
              NavigationRail(
                selectedIndex: currentIndex,
                onDestinationSelected: onDestinationSelected,
                extended: false,
                labelType: NavigationRailLabelType.all,
                destinations: [
                  for (final d in destinations)
                    NavigationRailDestination(
                      icon: d.icon,
                      selectedIcon: d.selectedIcon,
                      label: Text(d.label),
                    ),
                ],
              ),
              VerticalDivider(
                width: 1,
                thickness: 1,
                color: theme.colorScheme.outlineVariant,
              ),
              Expanded(child: MaxWidthBox(child: effectiveContent)),
            ],
          ),
        );
      case WindowSize.expanded:
        scaffold = Scaffold(
          body: Row(
            children: [
              ExtendedNavigationRail(
                currentIndex: currentIndex,
                onDestinationSelected: onDestinationSelected,
                destinations: destinations,
                header: _BrandRailHeader(isDark: isDark),
              ),
              VerticalDivider(
                width: 1,
                thickness: 1,
                color: theme.colorScheme.outlineVariant,
              ),
              Expanded(child: effectiveContent),
            ],
          ),
        );
    }

    return Shortcuts(
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.digit1, alt: true): _SwitchTabIntent(
          0,
        ),
        SingleActivator(LogicalKeyboardKey.digit2, alt: true): _SwitchTabIntent(
          1,
        ),
        SingleActivator(LogicalKeyboardKey.digit3, alt: true): _SwitchTabIntent(
          2,
        ),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          _SwitchTabIntent: CallbackAction<_SwitchTabIntent>(
            onInvoke: (intent) => onDestinationSelected(intent.index),
          ),
        },
        child: Focus(autofocus: true, child: scaffold),
      ),
    );
  }
}

/// Bottom navigation bar with a full-width top divider and a thick accent line
/// sliding above the active destination (drawn on top of the opaque bar).
class _CompactNavigationBar extends StatelessWidget {
  const _CompactNavigationBar({
    required this.currentIndex,
    required this.onDestinationSelected,
    required this.destinations,
  });

  static const double _accentWidth = 64;
  static const double _accentHeight = 3;

  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<AdaptiveScaffoldDestination> destinations;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final motion = GastroMotion.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final segment = constraints.maxWidth / destinations.length;
        final accentStart =
            segment * currentIndex + (segment - _accentWidth) / 2;

        return Stack(
          children: [
            NavigationBar(
              selectedIndex: currentIndex,
              onDestinationSelected: onDestinationSelected,
              destinations: [
                for (final d in destinations)
                  NavigationDestination(
                    icon: d.icon,
                    selectedIcon: d.selectedIcon,
                    label: d.label,
                  ),
              ],
            ),
            PositionedDirectional(
              start: 0,
              end: 0,
              top: 0,
              height: 1,
              child: IgnorePointer(
                child: ColoredBox(color: colors.outlineVariant),
              ),
            ),
            AnimatedPositionedDirectional(
              duration: motion.base,
              curve: motion.enter,
              start: accentStart,
              top: 0,
              width: _accentWidth,
              height: _accentHeight,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.primary,
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(2),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Extended side rail where the active destination is a full-width pill
/// (tinted fill, outline and thick leading accent) styled by the
/// `NavigationRailTheme` of [GastroTheme].
class ExtendedNavigationRail extends StatelessWidget {
  const ExtendedNavigationRail({
    super.key,
    required this.currentIndex,
    required this.onDestinationSelected,
    required this.destinations,
    required this.header,
  });

  static const double _width = 220;

  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<AdaptiveScaffoldDestination> destinations;
  final Widget header;

  @override
  Widget build(BuildContext context) {
    final railTheme = Theme.of(context).navigationRailTheme;

    return Material(
      color: railTheme.backgroundColor,
      child: SafeArea(
        child: SizedBox(
          width: _width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: GastroSpacing.mdValue,
                  ),
                  children: [
                    for (var i = 0; i < destinations.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: GastroSpacing.smValue,
                        ),
                        child: _ExtendedRailItem(
                          destination: destinations[i],
                          selected: i == currentIndex,
                          onTap: () => onDestinationSelected(i),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExtendedRailItem extends StatelessWidget {
  const _ExtendedRailItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final AdaptiveScaffoldDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final railTheme = Theme.of(context).navigationRailTheme;
    const plainShape = RoundedRectangleBorder(
      borderRadius: GastroRadius.mdBorderVal,
    );
    final ShapeBorder shape = selected
        ? (railTheme.indicatorShape ?? plainShape)
        : plainShape;
    final iconTheme =
        (selected
            ? railTheme.selectedIconTheme
            : railTheme.unselectedIconTheme) ??
        const IconThemeData();
    final labelStyle = selected
        ? railTheme.selectedLabelTextStyle
        : railTheme.unselectedLabelTextStyle;
    final icon = selected
        ? (destination.selectedIcon ?? destination.icon)
        : destination.icon;

    return Semantics(
      selected: selected,
      child: Material(
        color: selected ? railTheme.indicatorColor : Colors.transparent,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          customBorder: shape,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: GastroSpacing.lgValue,
                vertical: GastroSpacing.smValue,
              ),
              child: Row(
                children: [
                  IconTheme(data: iconTheme, child: icon),
                  const SizedBox(width: GastroSpacing.mdValue),
                  Expanded(
                    child: Text(
                      destination.label,
                      style: labelStyle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandRailHeader extends StatelessWidget {
  const _BrandRailHeader({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: GastroSpacing.lgValue,
        right: GastroSpacing.lgValue,
        top: GastroSpacing.lgValue,
        bottom: GastroSpacing.xlValue,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            isDark ? BrandAssets.symbolDark : BrandAssets.symbol,
            width: 28,
            height: 28,
          ),
          const SizedBox(width: GastroSpacing.smValue),
          SvgPicture.asset(
            isDark ? BrandAssets.wordmarkDark : BrandAssets.wordmarkLight,
            height: 20,
          ),
        ],
      ),
    );
  }
}
