import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/containers/gg_card.dart';
import 'package:gastrogit/design_system/components/feedback/gg_snackbar.dart';
import 'package:gastrogit/design_system/components/gg_tone.dart';
import 'package:gastrogit/design_system/components/overlays/gg_bottom_sheet.dart';
import 'package:gastrogit/design_system/components/states/gg_error_state.dart';
import 'package:gastrogit/design_system/components/states/gg_loading_indicator.dart';
import 'package:gastrogit/design_system/tokens/gastro_breakpoints.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';
import 'package:gastrogit/design_system/tokens/gastro_typography.dart';
import 'package:gastrogit/features/moderation/presentation/data_export_provider.dart';

/// Opens the GDPR personal data export preview sheet (compact) or dialog (wide).
Future<void> showDataExportSheet(BuildContext context) async {
  final isCompact = WindowSize.of(context) == WindowSize.compact;

  if (isCompact) {
    await showGgBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => const FractionallySizedBox(
        heightFactor: 0.85,
        child: DataExportSheet(),
      ),
    );
  } else {
    await showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600, maxHeight: 680),
          child: const Padding(
            padding: EdgeInsets.all(GastroSpacing.lgValue),
            child: DataExportSheet(),
          ),
        ),
      ),
    );
  }
}

/// Displays a GDPR JSON data export summary, scrollable preview, and one-tap copy button.
class DataExportSheet extends ConsumerWidget {
  const DataExportSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final archiveAsync = ref.watch(dataExportArchiveProvider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.dataExportTitle,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close_rounded),
              tooltip: l10n.actionCancel,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
        const SizedBox(height: GastroSpacing.smValue),
        Flexible(
          child: archiveAsync.when(
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(GastroSpacing.xlValue),
                child: GgLoadingIndicator(),
              ),
            ),
            error: (err, _) => GgErrorState(
              title: l10n.errorGeneric,
              message: err.toString(),
              onRetry: () => ref.invalidate(dataExportArchiveProvider),
            ),
            data: (archive) {
              final locale = Localizations.localeOf(context).toString();
              final dateFormatted = DateFormat.yMMMd(
                locale,
              ).add_Hm().format(archive.exportedAt.toLocal());

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.dataExportSummary(
                      dateFormatted,
                      archive.recipeCount,
                      archive.commitCount,
                    ),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: GastroSpacing.mdValue),
                  Flexible(
                    child: GgCard(
                      child: SingleChildScrollView(
                        child: SelectableText(
                          archive.formattedJson,
                          style: GastroTypography.mono.copyWith(fontSize: 12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: GastroSpacing.lgValue),
                  GgButton(
                    label: l10n.dataExportCopyJson,
                    variant: GgButtonVariant.primary,
                    icon: const Icon(Icons.copy_rounded),
                    expand: true,
                    onPressed: () async {
                      await Clipboard.setData(
                        ClipboardData(text: archive.formattedJson),
                      );
                      if (context.mounted) {
                        showGgSnackbar(
                          context,
                          message: l10n.dataExportCopied,
                          tone: GgTone.success,
                        );
                      }
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
