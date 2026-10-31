import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/core/network/connectivity/connectivity_controller.dart';
import 'package:gastrogit/design_system/components/feedback/gg_banner.dart';
import 'package:gastrogit/design_system/components/gg_tone.dart';
import 'package:gastrogit/design_system/tokens/gastro_motion.dart';

/// Wraps [child] and displays an animated offline [GgBanner] at the top of the viewport
/// whenever [isOfflineProvider] evaluates to true (ADR-018 §9).
class OfflineBannerHost extends ConsumerWidget {
  final Widget child;

  const OfflineBannerHost({
    required this.child,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOffline = ref.watch(isOfflineProvider);
    final motion = GastroMotion.of(context);

    return Column(
      children: [
        AnimatedSize(
          duration: motion.fast,
          curve: motion.enter,
          child: isOffline
              ? GgBanner(
                  tone: GgTone.warning,
                  message: context.l10n.offlineBanner,
                )
              : const SizedBox(width: double.infinity, height: 0),
        ),
        Expanded(child: child),
      ],
    );
  }
}
