import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/feedback/gg_snackbar.dart';
import 'package:gastrogit/design_system/components/gg_tone.dart';
import 'package:gastrogit/design_system/components/inputs/gg_text_field.dart';
import 'package:gastrogit/design_system/components/overlays/gg_bottom_sheet.dart';
import 'package:gastrogit/design_system/domain/recipe_address.dart';
import 'package:gastrogit/design_system/theme/theme_context_ext.dart';
import 'package:gastrogit/design_system/tokens/gastro_breakpoints.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';
import 'package:gastrogit/design_system/tokens/gastro_typography.dart';
import 'package:gastrogit/features/moderation/data/moderation_repository.dart';
import 'package:gastrogit/features/moderation/domain/report_reason_view.dart';

/// Opens the UGC recipe moderation report sheet (compact) or dialog (wide).
///
/// Returns `true` if the report was submitted successfully.
Future<bool> showReportRecipeSheet(
  BuildContext context, {
  required String ownerHandle,
  required String recipeSlug,
}) {
  return _showReportSheet(
    context,
    ownerHandle: ownerHandle,
    recipeSlug: recipeSlug,
  );
}

/// Opens the UGC chef profile moderation report sheet (compact) or dialog (wide).
///
/// Returns `true` if the report was submitted successfully.
Future<bool> showReportChefSheet(
  BuildContext context, {
  required String ownerHandle,
}) {
  return _showReportSheet(context, ownerHandle: ownerHandle, recipeSlug: null);
}

Future<bool> _showReportSheet(
  BuildContext context, {
  required String ownerHandle,
  required String? recipeSlug,
}) async {
  final l10n = context.l10n;
  final isCompact = WindowSize.of(context) == WindowSize.compact;

  final bool? submitted;
  if (isCompact) {
    submitted = await showGgBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: SingleChildScrollView(
          child: ReportRecipeSheet(
            ownerHandle: ownerHandle,
            recipeSlug: recipeSlug,
          ),
        ),
      ),
    );
  } else {
    submitted = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(GastroSpacing.lgValue),
              child: ReportRecipeSheet(
                ownerHandle: ownerHandle,
                recipeSlug: recipeSlug,
              ),
            ),
          ),
        ),
      ),
    );
  }

  if (submitted == true && context.mounted) {
    showGgSnackbar(context, message: l10n.reportSuccess, tone: GgTone.success);
  }
  return submitted ?? false;
}

/// Modal form allowing an authenticated chef to report a public recipe or chef profile.
class ReportRecipeSheet extends ConsumerStatefulWidget {
  const ReportRecipeSheet({
    required this.ownerHandle,
    this.recipeSlug,
    super.key,
  });

  final String ownerHandle;
  final String? recipeSlug;

  @override
  ConsumerState<ReportRecipeSheet> createState() => _ReportRecipeSheetState();
}

class _ReportRecipeSheetState extends ConsumerState<ReportRecipeSheet> {
  ReportReasonView _selectedReason = ReportReasonView.spam;
  final TextEditingController _detailsController = TextEditingController();
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  bool get _canSubmit {
    if (_isSubmitting) return false;
    if (_selectedReason.requiresDetails) {
      return _detailsController.text.trim().isNotEmpty;
    }
    return true;
  }

  String _reasonLabel(BuildContext context, ReportReasonView reason) {
    final l10n = context.l10n;
    return switch (reason) {
      ReportReasonView.spam => l10n.reportReasonSpam,
      ReportReasonView.inappropriate => l10n.reportReasonInappropriate,
      ReportReasonView.copyright => l10n.reportReasonCopyright,
      ReportReasonView.other => l10n.reportReasonOther,
    };
  }

  Future<void> _submit() async {
    if (!_canSubmit) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final repo = ref.read(moderationRepositoryProvider);
    final slug = widget.recipeSlug;
    final result = slug != null
        ? await repo.reportRecipe(
            ownerHandle: widget.ownerHandle,
            recipeSlug: slug,
            reason: _selectedReason,
            details: _detailsController.text,
          )
        : await repo.reportUserProfile(
            ownerHandle: widget.ownerHandle,
            reason: _selectedReason,
            details: _detailsController.text,
          );

    if (!mounted) return;
    result.when(
      ok: (_) {
        Navigator.of(context).pop(true);
      },
      err: (failure) {
        setState(() {
          _isSubmitting = false;
          _errorMessage = failure.detail ?? context.l10n.errorGeneric;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isChefReport = widget.recipeSlug == null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          isChefReport ? l10n.reportChefTitle : l10n.reportRecipeTitle,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: GastroSpacing.xsValue),
        if (isChefReport)
          Text(
            '@${widget.ownerHandle}',
            style: GastroTypography.mono.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          )
        else
          RecipeAddress(
            ownerHandle: widget.ownerHandle,
            slug: widget.recipeSlug!,
          ),
        const SizedBox(height: GastroSpacing.smValue),
        Text(
          isChefReport ? l10n.reportChefSubtitle : l10n.reportRecipeSubtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: GastroSpacing.mdValue),
        for (final reason in ReportReasonView.values)
          RadioListTile<ReportReasonView>(
            contentPadding: EdgeInsets.zero,
            title: Text(_reasonLabel(context, reason)),
            value: reason,
            groupValue: _selectedReason,
            onChanged: _isSubmitting
                ? null
                : (val) {
                    if (val != null) {
                      setState(() => _selectedReason = val);
                    }
                  },
          ),
        const SizedBox(height: GastroSpacing.smValue),
        GgTextField(
          label: l10n.reportDetailsLabel,
          hint: isChefReport
              ? l10n.reportChefDetailsHint
              : l10n.reportDetailsHint,
          helper: _selectedReason.requiresDetails
              ? l10n.reportDetailsRequiredHelper
              : null,
          controller: _detailsController,
          maxLines: 3,
          maxLength: 500,
          enabled: !_isSubmitting,
          onChanged: (_) => setState(() {}),
        ),
        if (_errorMessage != null) ...[
          const SizedBox(height: GastroSpacing.smValue),
          Text(
            _errorMessage!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: context.colors.error,
            ),
          ),
        ],
        const SizedBox(height: GastroSpacing.lgValue),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: GastroSpacing.smValue,
          runSpacing: GastroSpacing.xsValue,
          children: [
            GgButton(
              label: l10n.actionCancel,
              variant: GgButtonVariant.ghost,
              onPressed: _isSubmitting
                  ? null
                  : () => Navigator.of(context).pop(false),
            ),
            GgButton(
              label: l10n.reportSubmit,
              variant: GgButtonVariant.primary,
              isLoading: _isSubmitting,
              onPressed: _canSubmit ? _submit : null,
            ),
          ],
        ),
      ],
    );
  }
}
