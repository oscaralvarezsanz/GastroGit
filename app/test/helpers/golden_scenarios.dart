import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';

/// Represents a scenario to be tested across themes (and optionally locales).
class GoldenScenario {
  const GoldenScenario({required this.name, this.child, this.builder})
    : assert(
        child != null || builder != null,
        'Provide either child or builder',
      );

  const GoldenScenario.builder({required this.name, required this.builder})
    : child = null;

  final String name;
  final Widget? child;
  final WidgetBuilder? builder;

  Widget build(BuildContext context) {
    if (builder != null) {
      return builder!(context);
    }
    return child!;
  }
}

/// Helper that wraps [goldenTest], creating a grid of light/dark (and optionally en/es)
/// scenarios with constrained widths (default max width 400, or wide variant at 1024).
void gastroGoldenGroup(
  String name,
  List<GoldenScenario> scenarios, {
  String? fileName,
  bool locales = false,
  double maxWidth = 400.0,
  BoxConstraints? constraints,
  List<Override> overrides = const [],
}) {
  final effectiveConstraints =
      constraints ?? BoxConstraints(maxWidth: maxWidth);
  final effectiveFileName =
      fileName ?? name.toLowerCase().replaceAll(RegExp(r'\s+'), '_');

  goldenTest(
    name,
    fileName: effectiveFileName,
    builder: () {
      final children = <Widget>[];

      for (final scenario in scenarios) {
        if (locales) {
          for (final locale in const [Locale('en'), Locale('es')]) {
            children.add(
              GoldenTestScenario(
                name: '${scenario.name} - Light [${locale.languageCode}]',
                child: _buildThemedScenario(
                  theme: GastroTheme.light(),
                  locale: locale,
                  scenario: scenario,
                  constraints: effectiveConstraints,
                  overrides: overrides,
                ),
              ),
            );
            children.add(
              GoldenTestScenario(
                name: '${scenario.name} - Dark [${locale.languageCode}]',
                child: _buildThemedScenario(
                  theme: GastroTheme.dark(),
                  locale: locale,
                  scenario: scenario,
                  constraints: effectiveConstraints,
                  overrides: overrides,
                ),
              ),
            );
          }
        } else {
          children.add(
            GoldenTestScenario(
              name: '${scenario.name} - Light',
              child: _buildThemedScenario(
                theme: GastroTheme.light(),
                locale: const Locale('en'),
                scenario: scenario,
                constraints: effectiveConstraints,
                overrides: overrides,
              ),
            ),
          );
          children.add(
            GoldenTestScenario(
              name: '${scenario.name} - Dark',
              child: _buildThemedScenario(
                theme: GastroTheme.dark(),
                locale: const Locale('en'),
                scenario: scenario,
                constraints: effectiveConstraints,
                overrides: overrides,
              ),
            ),
          );
        }
      }

      return GoldenTestGroup(columns: 2, children: children);
    },
  );
}

Widget _buildThemedScenario({
  required ThemeData theme,
  required Locale locale,
  required GoldenScenario scenario,
  required BoxConstraints constraints,
  List<Override> overrides = const [],
}) {
  return ProviderScope(
    overrides: overrides,
    child: Theme(
      data: theme,
      child: MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Localizations(
          locale: locale,
          delegates: AppLocalizations.localizationsDelegates,
          child: Material(
            color: theme.scaffoldBackgroundColor,
            child: ConstrainedBox(
              constraints: constraints,
              child: Builder(builder: (context) => scenario.build(context)),
            ),
          ),
        ),
      ),
    ),
  );
}
