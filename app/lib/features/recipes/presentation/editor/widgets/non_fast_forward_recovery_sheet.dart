import 'package:flutter/material.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/containers/gg_card.dart';
import 'package:gastrogit/design_system/components/inputs/gg_text_field.dart';
import 'package:gastrogit/design_system/components/overlays/gg_bottom_sheet.dart';
import 'package:gastrogit/design_system/theme/theme_context_ext.dart';
import 'package:gastrogit/design_system/tokens/gastro_breakpoints.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';
import 'package:gastrogit/features/recipes/domain/branch_name_validator.dart';
import 'package:gastrogit/features/recipes/domain/services/slug_generators.dart';

/// Zero-jargon HTTP 409 NON_FAST_FORWARD Conflict Recovery Sheet / Dialog (ADR-012, ADR-019 §6).
class NonFastForwardRecoverySheet extends StatefulWidget {
  const NonFastForwardRecoverySheet({
    required this.whatChanged,
    required this.onSaveAsVariant,
    required this.onReviewLatest,
    super.key,
  });

  final String whatChanged;
  final ValueChanged<String> onSaveAsVariant;
  final VoidCallback onReviewLatest;

  /// Shows the conflict recovery view as a responsive bottom sheet or dialog.
  static Future<void> show({
    required BuildContext context,
    required String whatChanged,
    required ValueChanged<String> onSaveAsVariant,
    required VoidCallback onReviewLatest,
  }) {
    final windowSize = WindowSize.of(context);
    final sheet = NonFastForwardRecoverySheet(
      whatChanged: whatChanged,
      onSaveAsVariant: (branch) {
        Navigator.of(context, rootNavigator: true).pop();
        onSaveAsVariant(branch);
      },
      onReviewLatest: () {
        Navigator.of(context, rootNavigator: true).pop();
        onReviewLatest();
      },
    );

    if (windowSize == WindowSize.compact) {
      return showGgBottomSheet<void>(context: context, builder: (_) => sheet);
    } else {
      return showDialog<void>(
        context: context,
        builder: (ctx) => Dialog(
          backgroundColor: Theme.of(ctx).colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: SingleChildScrollView(child: sheet),
          ),
        ),
      );
    }
  }

  @override
  State<NonFastForwardRecoverySheet> createState() =>
      _NonFastForwardRecoverySheetState();
}

class _NonFastForwardRecoverySheetState
    extends State<NonFastForwardRecoverySheet> {
  late final TextEditingController _branchController;
  String? _branchError;

  @override
  void initState() {
    super.initState();
    String derivedBranch;
    try {
      derivedBranch = widget.whatChanged.trim().isNotEmpty
          ? BranchSlugGenerator.fromExperimentTitle(widget.whatChanged)
          : 'exp/new-variant';
    } catch (_) {
      derivedBranch = 'exp/new-variant';
    }
    _branchController = TextEditingController(text: derivedBranch);
  }

  @override
  void dispose() {
    _branchController.dispose();
    super.dispose();
  }

  void _validateBranch(String val) {
    final validationError = BranchNameValidator.validate(val.trim());
    setState(() {
      _branchError = validationError != null
          ? BranchNameValidator.getErrorMessage(validationError, context.l10n)
          : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = context.colors;

    return Padding(
      padding: const EdgeInsets.all(GastroSpacing.lgValue),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.fork_right_rounded, color: cs.primary, size: 28),
              const SizedBox(width: GastroSpacing.smValue),
              Expanded(
                child: Text(
                  l10n.recipeEditorConflictTitle,
                  style: context.text.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: GastroSpacing.xsValue),
          Text(
            l10n.recipeEditorConflictSubtitle,
            style: context.text.bodyMedium?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: GastroSpacing.lgValue),
          // Option 1: Save as a new Variant (Recommended)
          GgCard(
            padding: const EdgeInsets.all(GastroSpacing.mdValue),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.star_rounded,
                      size: 18,
                      color: context.colors.tertiary,
                    ),
                    const SizedBox(width: GastroSpacing.xsValue),
                    Expanded(
                      child: Text(
                        l10n.recipeEditorConflictSaveVariant,
                        style: context.text.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: GastroSpacing.xsValue),
                Text(
                  l10n.recipeEditorConflictSaveVariantDesc(
                    _branchController.text,
                  ),
                  style: context.text.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: GastroSpacing.smValue),
                GgTextField(
                  label: 'Variant Branch Name',
                  controller: _branchController,
                  monospace: true,
                  errorText: _branchError,
                  onChanged: (val) {
                    _validateBranch(val);
                  },
                ),
                const SizedBox(height: GastroSpacing.mdValue),
                SizedBox(
                  width: double.infinity,
                  child: GgButton(
                    label: l10n.recipeEditorConflictSaveVariant,
                    onPressed:
                        _branchError == null &&
                            _branchController.text.trim().isNotEmpty
                        ? () => widget.onSaveAsVariant(
                            _branchController.text.trim(),
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: GastroSpacing.mdValue),
          // Option 2: Review against latest version
          GgCard(
            padding: const EdgeInsets.all(GastroSpacing.mdValue),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.recipeEditorConflictReviewLatest,
                  style: context.text.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: GastroSpacing.xsValue),
                Text(
                  l10n.recipeEditorConflictReviewLatestDesc,
                  style: context.text.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: GastroSpacing.mdValue),
                SizedBox(
                  width: double.infinity,
                  child: GgButton(
                    variant: GgButtonVariant.secondary,
                    label: l10n.recipeEditorConflictReviewLatest,
                    onPressed: widget.onReviewLatest,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
