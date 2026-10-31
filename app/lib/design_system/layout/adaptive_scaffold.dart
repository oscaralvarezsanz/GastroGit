import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gastrogit/core/network/connectivity/offline_banner_host.dart';
import 'package:gastrogit/core/widgets/env_ribbon.dart';
import 'package:gastrogit/design_system/brand_assets.dart';
import 'package:gastrogit/design_system/layout/max_width_box.dart';
import 'package:gastrogit/design_system/tokens/gastro_breakpoints.dart';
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
/// - Wraps the content in [OfflineBannerHost] and [EnvRibbon] automatically.
class AdaptiveScaffold extends StatelessWidget {
  const AdaptiveScaffold({
    super.key,
    required this.currentIndex,
    required this.onDestinationSelected,
    required this.destinations,
    required this.body,
  });

  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<AdaptiveScaffoldDestination> destinations;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final windowSize = WindowSize.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Widget scaffold;
    switch (windowSize) {
      case WindowSize.compact:
        scaffold = Scaffold(
          body: EnvRibbon(
            child: OfflineBannerHost(
              child: body,
            ),
          ),
          bottomNavigationBar: NavigationBar(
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
        );
      case WindowSize.medium:
        scaffold = Scaffold(
          body: EnvRibbon(
            child: OfflineBannerHost(
              child: Row(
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
                  Expanded(
                    child: MaxWidthBox(
                      child: body,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      case WindowSize.expanded:
        scaffold = Scaffold(
          body: EnvRibbon(
            child: OfflineBannerHost(
              child: Row(
                children: [
                  NavigationRail(
                    selectedIndex: currentIndex,
                    onDestinationSelected: onDestinationSelected,
                    extended: true,
                    minExtendedWidth: 220,
                    leading: _BrandRailHeader(isDark: isDark),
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
                  Expanded(
                    child: body,
                  ),
                ],
              ),
            ),
          ),
        );
    }

    return Shortcuts(
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.digit1, alt: true): _SwitchTabIntent(0),
        SingleActivator(LogicalKeyboardKey.digit2, alt: true): _SwitchTabIntent(1),
        SingleActivator(LogicalKeyboardKey.digit3, alt: true): _SwitchTabIntent(2),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          _SwitchTabIntent: CallbackAction<_SwitchTabIntent>(
            onInvoke: (intent) => onDestinationSelected(intent.index),
          ),
        },
        child: Focus(
          autofocus: true,
          child: scaffold,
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
            BrandAssets.symbol,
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
