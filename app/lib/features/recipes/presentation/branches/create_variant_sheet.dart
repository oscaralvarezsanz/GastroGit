import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/core/routing/app_routes.dart';
import 'package:gastrogit/design_system/brand_assets.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/buttons/gg_icon_button.dart';
import 'package:gastrogit/design_system/components/containers/gg_chip.dart';
import 'package:gastrogit/design_system/components/feedback/gg_snackbar.dart';
import 'package:gastrogit/design_system/components/gg_tone.dart';
import 'package:gastrogit/design_system/components/inputs/gg_text_field.dart';
import 'package:gastrogit/design_system/components/overlays/gg_bottom_sheet.dart';
import 'package:gastrogit/design_system/domain/formatters/branch_label_formatter.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/design_system/theme/theme_context_ext.dart';
import 'package:gastrogit/design_system/tokens/gastro_breakpoints.dart';
import 'package:gastrogit/features/recipes/domain/branch_name_validator.dart';
import 'package:gastrogit/features/recipes/domain/services/slug_generators.dart';
import 'package:gastrogit/features/recipes/presentation/branches/branches_controller.dart';

/// Preset definition for quick culinary experiment branches.
class _CulinaryPresetItem {
  const _CulinaryPresetItem({required this.label, required this.slug});

  final String label;
  final String slug;
}

/// Displays the friendly variant creation sheet or dialog (ADR-012, ADR-019 §6).
Future<BranchView?> showCreateVariantSheet(
  BuildContext context, {
  required String owner,
  required String slug,
  required String sourceCommitId,
  String? sourceBranchName,
}) async {
  final windowSize = WindowSize.of(context);
  final isCompact = windowSize == WindowSize.compact;

  if (isCompact) {
    return showGgBottomSheet<BranchView>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SingleChildScrollView(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: CreateVariantSheet(
          owner: owner,
          slug: slug,
          sourceCommitId: sourceCommitId,
          sourceBranchName: sourceBranchName,
        ),
      ),
    );
  } else {
    return showDialog<BranchView>(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ctx.tokens.radius.lg),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            child: CreateVariantSheet(
              owner: owner,
              slug: slug,
              sourceCommitId: sourceCommitId,
              sourceBranchName: sourceBranchName,
            ),
          ),
        ),
      ),
    );
  }
}

/// Content widget for creating a variant / branch.
class CreateVariantSheet extends ConsumerStatefulWidget {
  const CreateVariantSheet({
    super.key,
    required this.owner,
    required this.slug,
    required this.sourceCommitId,
    this.sourceBranchName,
  });

  final String owner;
  final String slug;
  final String sourceCommitId;
  final String? sourceBranchName;

  @override
  ConsumerState<CreateVariantSheet> createState() => _CreateVariantSheetState();
}

class _CreateVariantSheetState extends ConsumerState<CreateVariantSheet> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _customIdController = TextEditingController();

  bool _isEditingCustomId = false;
  bool _isSubmitting = false;
  String? _conflictError;
  int? _selectedPresetIndex;

  @override
  void initState() {
    super.initState();
    _customIdController.text = 'exp/experiment';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _customIdController.dispose();
    super.dispose();
  }

  List<_CulinaryPresetItem> _getPresets() {
    final l10n = context.l10n;
    return [
      _CulinaryPresetItem(label: l10n.presetSpicier, slug: 'exp/spicier'),
      _CulinaryPresetItem(
        label: l10n.presetPlantBased,
        slug: 'exp/plant-based',
      ),
      _CulinaryPresetItem(
        label: l10n.presetQuickWeeknight,
        slug: 'exp/quick-weeknight',
      ),
      _CulinaryPresetItem(label: l10n.presetExtraRich, slug: 'exp/extra-rich'),
      _CulinaryPresetItem(label: l10n.presetMilder, slug: 'exp/milder'),
    ];
  }

  void _onTitleChanged(String value) {
    setState(() {
      _conflictError = null;
      _selectedPresetIndex = null;
      if (!_isEditingCustomId) {
        _customIdController.text = BranchSlugGenerator.fromExperimentTitle(
          value,
        );
      }
    });
  }

  void _onPresetSelected(int index, _CulinaryPresetItem preset) {
    setState(() {
      _selectedPresetIndex = index;
      _conflictError = null;
      _titleController.text = preset.label;
      _customIdController.text = preset.slug;
    });
  }

  String get _effectiveBranchId => _customIdController.text.trim();

  BranchValidationError? get _validationError =>
      BranchNameValidator.validate(_effectiveBranchId);

  bool get _isValid => _validationError == null;

  Future<void> _submit() async {
    if (!_isValid || _isSubmitting) return;

    setState(() {
      _isSubmitting = true;
      _conflictError = null;
    });

    final controller = ref.read(
      branchesControllerProvider(widget.owner, widget.slug).notifier,
    );

    final result = await controller.createBranch(
      branchName: _effectiveBranchId,
      sourceCommitId: widget.sourceCommitId,
    );

    if (!mounted) return;

    setState(() => _isSubmitting = false);

    final l10n = context.l10n;
    switch (result) {
      case Ok(:final value):
        Navigator.of(context).pop(value);
        showGgSnackbar(
          context,
          message: l10n.createVariantSuccessMessage(value.name),
          tone: GgTone.success,
        );
        unawaited(
          context.push(
            AppRoutes.recipeBranch(widget.owner, widget.slug, value.name),
          ),
        );
      case Err(:final error):
        if (error is ConflictFailure) {
          setState(() {
            _isEditingCustomId = true;
            _conflictError = l10n.createVariantConflictError;
          });
        } else {
          showGgSnackbar(
            context,
            message: error.detail ?? 'Failed to create variant',
            tone: GgTone.error,
          );
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.tokens.spacing;
    final shortHash = widget.sourceCommitId.length >= 7
        ? widget.sourceCommitId.substring(0, 7)
        : widget.sourceCommitId;
    final sourceBranch = widget.sourceBranchName ?? 'main';
    final sourceFriendlyName = BranchLabelFormatter.displayName(
      sourceBranch,
      l10n,
      isDefault: sourceBranch == 'main',
    );
    final presets = _getPresets();

    return Padding(
      padding: EdgeInsets.all(spacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.createVariantTitle,
            style: context.text.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: spacing.xs),
          Text(
            l10n.createVariantBranchingExplanation(
              sourceFriendlyName,
              sourceBranch,
              shortHash,
            ),
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          SizedBox(height: spacing.md),
          GgTextField(
            label: l10n.createVariantExperimentPrompt,
            hint: l10n.createVariantExperimentHint,
            controller: _titleController,
            onChanged: _onTitleChanged,
          ),
          SizedBox(height: spacing.sm),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < presets.length; i++) ...[
                  if (i > 0) SizedBox(width: spacing.xs),
                  GgChip(
                    label: presets[i].label,
                    selected: _selectedPresetIndex == i,
                    onSelected: (_) => _onPresetSelected(i, presets[i]),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: spacing.md),
          // Monospace Preview Row
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: spacing.md,
              vertical: spacing.sm,
            ),
            decoration: BoxDecoration(
              color: context.colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(context.tokens.radius.sm),
              border: Border.all(
                color: _conflictError != null
                    ? context.colors.error
                    : context.colors.outlineVariant,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: spacing.xs,
                    runSpacing: spacing.xs,
                    children: [
                      Text(
                        l10n.createVariantGitPreviewLabel,
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      SvgPicture.asset(
                        BrandAssets.iconBranch,
                        width: 14,
                        height: 14,
                        excludeFromSemantics: true,
                        colorFilter: ColorFilter.mode(
                          context.colors.onSurfaceVariant,
                          BlendMode.srcIn,
                        ),
                      ),
                      Text(
                        _effectiveBranchId,
                        style: context.tokens.mono.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: context.colors.onSurface,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                GgIconButton(
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  semanticLabel: l10n.createVariantEditId,
                  tooltip: l10n.createVariantEditId,
                  onPressed: () {
                    setState(() {
                      _isEditingCustomId = !_isEditingCustomId;
                    });
                  },
                ),
              ],
            ),
          ),
          if (_isEditingCustomId) ...[
            SizedBox(height: spacing.sm),
            GgTextField(
              label: l10n.createVariantBranchIdLabel,
              monospace: true,
              controller: _customIdController,
              errorText:
                  _conflictError ??
                  BranchNameValidator.getErrorMessage(_validationError, l10n),
              onChanged: (_) {
                setState(() {
                  _conflictError = null;
                });
              },
            ),
          ] else if (_conflictError != null) ...[
            SizedBox(height: spacing.xs),
            Text(
              _conflictError!,
              style: context.text.bodySmall?.copyWith(
                color: context.colors.error,
              ),
            ),
          ],
          SizedBox(height: spacing.lg),
          GgButton(
            label: l10n.createVariantSubmitButton,
            isLoading: _isSubmitting,
            onPressed: _isValid ? _submit : null,
          ),
        ],
      ),
    );
  }
}
