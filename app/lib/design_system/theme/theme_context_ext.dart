import 'package:flutter/material.dart';
import 'gastro_tokens.dart';

/// Ergonomic context extensions for accessing GastroGit design tokens and theme values.
extension ThemeContextExtension on BuildContext {
  /// Resolves the current [GastroTokens] extension from the nearest [Theme].
  GastroTokens get tokens {
    final tokens = Theme.of(this).extension<GastroTokens>();
    assert(
      tokens != null,
      'GastroTokens extension not found on ThemeData. Ensure GastroTheme is used.',
    );
    return tokens!;
  }

  /// Shorthand for `Theme.of(context).colorScheme`.
  ColorScheme get colors => Theme.of(this).colorScheme;

  /// Shorthand for `Theme.of(context).textTheme`.
  TextTheme get text => Theme.of(this).textTheme;
}
