import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../components/feedback/gg_snackbar.dart';
import '../theme/theme_context_ext.dart';

/// GastroGit monospace hash chip with tap-to-copy functionality (ADR-011, ADR-017 §8).
class CommitHash extends StatelessWidget {
  const CommitHash({
    super.key,
    required this.hash,
    this.length = 7,
    this.copyable = true,
  });

  final String hash;
  final int length;
  final bool copyable;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final visibleText = hash.substring(0, math.min(length, hash.length));
    final spacedHash = visibleText.split('').join(' ');

    final content = Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainer,
        borderRadius: BorderRadius.circular(context.tokens.radius.sm),
        border: Border.all(
          color: context.colors.outlineVariant,
          width: 0.5,
        ),
      ),
      child: Text(
        visibleText,
        style: context.tokens.mono.copyWith(
          fontSize: 12,
          color: context.colors.onSurfaceVariant,
        ),
      ),
    );

    return Semantics(
      label: l10n.semanticsCommitHash(spacedHash),
      hint: copyable ? l10n.semanticsDoubleTapToCopy : null,
      button: copyable,
      child: copyable
          ? InkWell(
              onTap: () async {
                await Clipboard.setData(ClipboardData(text: hash));
                if (context.mounted) {
                  showGgSnackbar(context, message: l10n.actionCopied);
                }
              },
              borderRadius: BorderRadius.circular(context.tokens.radius.sm),
              child: content,
            )
          : content,
    );
  }
}
