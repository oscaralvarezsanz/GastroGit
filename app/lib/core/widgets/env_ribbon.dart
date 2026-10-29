import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/core/config/app_environment.dart';
import 'package:gastrogit/core/config/environment_provider.dart';
import 'package:gastrogit/design_system/tokens/gastro_colors.dart';

/// Wraps [child] with an environment banner ribbon for non-production environments.
class EnvRibbon extends ConsumerWidget {
  final Widget child;
  final EnvName? envName;

  const EnvRibbon({
    super.key,
    required this.child,
    this.envName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeEnv = envName ?? ref.watch(environmentProvider).envName;

    if (activeEnv == EnvName.prod) {
      return child;
    }

    final ribbonText = switch (activeEnv) {
      EnvName.local => 'LOCAL',
      EnvName.staging => 'STAGING',
      EnvName.prod => '',
    };

    final ribbonColor = switch (activeEnv) {
      EnvName.local => GastroColors.light.tertiary,
      EnvName.staging => GastroColors.light.secondary,
      EnvName.prod => Colors.transparent,
    };

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Banner(
        message: ribbonText,
        location: BannerLocation.topEnd,
        color: ribbonColor,
        textStyle: TextStyle(
          color: GastroColors.light.surface,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.0,
        ),
        child: child,
      ),
    );
  }
}
