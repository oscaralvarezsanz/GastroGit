import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:gastrogit/core/errors/crash_reporter.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/design_system/components/containers/gg_card.dart';
import 'package:gastrogit/design_system/components/illustrations/gg_illustration.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';

/// Installs global Flutter, platform, and widget-build error boundaries
/// wired into a zero-PII [CrashReporter] (ADR-020 §2).
abstract final class AppErrorBoundary {
  static void install(CrashReporter reporter) {
    FlutterError.onError = (FlutterErrorDetails details) {
      reporter.recordError(
        details.exception,
        details.stack ?? StackTrace.current,
        context: details.context?.toDescription(),
        fatal: true,
      );
    };

    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      reporter.recordError(
        error,
        stack,
        context: 'PlatformDispatcher',
        fatal: true,
      );
      return true;
    };

    ErrorWidget.builder = (FlutterErrorDetails details) {
      return const GgFatalErrorFallback();
    };
  }
}

/// Editorial fallback widget rendered when a child widget throws during `build`.
class GgFatalErrorFallback extends StatelessWidget {
  const GgFatalErrorFallback({super.key});

  @override
  Widget build(BuildContext context) {
    final message = AppLocalizations.of(context).errorGeneric;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(GastroSpacing.lgValue),
        child: GgCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const GgIllustration(type: GgIllustrationType.error, height: 120),
              const SizedBox(height: GastroSpacing.mdValue),
              Text(
                message,
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
