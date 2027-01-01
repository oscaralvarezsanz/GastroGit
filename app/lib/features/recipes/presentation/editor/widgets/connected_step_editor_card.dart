import 'package:flutter/material.dart';
import 'package:gastrogit/core/errors/app_failure_l10n.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/design_system/components/buttons/gg_icon_button.dart';
import 'package:gastrogit/design_system/components/containers/gg_card.dart';
import 'package:gastrogit/design_system/components/inputs/gg_text_field.dart';
import 'package:gastrogit/design_system/domain/formatters/duration_formatter.dart';
import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/design_system/domain/models/step_view.dart';
import 'package:gastrogit/design_system/domain/photo_picker_tile.dart';
import 'package:gastrogit/design_system/theme/theme_context_ext.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';
import 'package:gastrogit/features/recipes/domain/services/connected_step_parser.dart';
import 'package:gastrogit/features/recipes/presentation/editor/models/recipe_editor_state.dart';
import 'package:gastrogit/features/recipes/presentation/editor/models/recipe_editor_validation.dart';

/// Connected step card with quick autocomplete chips, timer/temp sync, and reorder controls.
class ConnectedStepEditorCard extends StatefulWidget {
  const ConnectedStepEditorCard({
    required this.step,
    required this.availableIngredients,
    required this.onChanged,
    required this.onDelete,
    this.onMoveUp,
    this.onMoveDown,
    this.canMoveUp = false,
    this.canMoveDown = false,
    this.showPhotoPicker = false,
    this.photoUploadStatus,
    this.onPickPhoto,
    this.onRemovePhoto,
    this.onRetryPhoto,
    this.onPhotoAltTextChanged,
    super.key,
  });

  final StepView step;
  final List<IngredientView> availableIngredients;
  final ValueChanged<StepView> onChanged;
  final VoidCallback onDelete;
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;
  final bool canMoveUp;
  final bool canMoveDown;
  final bool showPhotoPicker;
  final PhotoUploadSlotState? photoUploadStatus;
  final VoidCallback? onPickPhoto;
  final VoidCallback? onRemovePhoto;
  final VoidCallback? onRetryPhoto;
  final ValueChanged<String>? onPhotoAltTextChanged;

  @override
  State<ConnectedStepEditorCard> createState() =>
      _ConnectedStepEditorCardState();
}

class _ConnectedStepEditorCardState extends State<ConnectedStepEditorCard> {
  late final TextEditingController _instructionController;

  @override
  void initState() {
    super.initState();
    _instructionController = TextEditingController(
      text: widget.step.instruction,
    );
  }

  @override
  void didUpdateWidget(covariant ConnectedStepEditorCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.step.instruction != widget.step.instruction &&
        _instructionController.text != widget.step.instruction) {
      _instructionController.text = widget.step.instruction;
    }
  }

  @override
  void dispose() {
    _instructionController.dispose();
    super.dispose();
  }

  void _onInstructionChanged(String text) {
    final inferredDuration =
        ConnectedStepParser.inferDurationSeconds(text) ??
        widget.step.durationSeconds;
    final inferredTemp =
        ConnectedStepParser.inferTemperature(text) ?? widget.step.temperature;

    widget.onChanged(
      widget.step.copyWith(
        instruction: text,
        durationSeconds: inferredDuration,
        temperature: inferredTemp,
      ),
    );
  }

  void _insertToken(String token) {
    final text = _instructionController.text;
    final selection = _instructionController.selection;

    final String newText;
    final int newCursorPos;

    if (selection.isValid && selection.start >= 0) {
      final before = text.substring(0, selection.start);
      final after = text.substring(selection.end);
      final spaceBefore = before.isNotEmpty && !before.endsWith(' ') ? ' ' : '';
      final spaceAfter = after.isNotEmpty && !after.startsWith(' ') ? ' ' : '';
      final insertion = '$spaceBefore$token$spaceAfter';
      newText = '$before$insertion$after';
      newCursorPos = selection.start + insertion.length;
    } else {
      final space = text.isNotEmpty && !text.endsWith(' ') ? ' ' : '';
      newText = '$text$space$token ';
      newCursorPos = newText.length;
    }

    _instructionController.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newCursorPos),
    );
    _onInstructionChanged(newText);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = context.colors;

    return Padding(
      padding: const EdgeInsets.only(bottom: GastroSpacing.smValue),
      child: GgCard(
        padding: const EdgeInsets.all(GastroSpacing.smValue),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Step number + Move controls + Delete
            Row(
              children: [
                Text(
                  l10n.recipeEditorStepNumber(widget.step.number),
                  style: context.text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                if (widget.onMoveUp != null || widget.canMoveUp)
                  GgIconButton(
                    icon: const Icon(Icons.arrow_upward_rounded),
                    tooltip: l10n.recipeEditorMoveUp,
                    semanticLabel: l10n.recipeEditorMoveUp,
                    onPressed: widget.canMoveUp ? widget.onMoveUp : null,
                  ),
                if (widget.onMoveDown != null || widget.canMoveDown)
                  GgIconButton(
                    icon: const Icon(Icons.arrow_downward_rounded),
                    tooltip: l10n.recipeEditorMoveDown,
                    semanticLabel: l10n.recipeEditorMoveDown,
                    onPressed: widget.canMoveDown ? widget.onMoveDown : null,
                  ),
                GgIconButton(
                  icon: const Icon(Icons.delete_outline_rounded),
                  tooltip: l10n.recipeEditorDeleteStep,
                  semanticLabel: l10n.recipeEditorDeleteStep,
                  onPressed: widget.onDelete,
                ),
              ],
            ),
            const SizedBox(height: GastroSpacing.xsValue),
            // Instruction Multiline Input
            GgTextField(
              label: '',
              controller: _instructionController,
              hint: l10n.recipeEditorStepInstructionHint,
              maxLines: 4,
              minLines: 2,
              onChanged: _onInstructionChanged,
            ),
            const SizedBox(height: GastroSpacing.xsValue),
            // Quick Insert Bar
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final ing in widget.availableIngredients)
                    Padding(
                      padding: const EdgeInsets.only(
                        right: GastroSpacing.xsValue,
                      ),
                      child: ActionChip(
                        label: Text(
                          '+ @${ing.slug}',
                          style: context.text.bodySmall?.copyWith(
                            color: cs.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        backgroundColor: cs.primaryContainer.withValues(
                          alpha: 0.5,
                        ),
                        onPressed: () => _insertToken('@${ing.slug}'),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.only(
                      right: GastroSpacing.xsValue,
                    ),
                    child: ActionChip(
                      label: Text(
                        l10n.recipeEditorQuickInsertTimer,
                        style: context.text.bodySmall,
                      ),
                      onPressed: () => _insertToken('[10 min]'),
                    ),
                  ),
                  ActionChip(
                    label: Text(
                      l10n.recipeEditorQuickInsertTemp,
                      style: context.text.bodySmall,
                    ),
                    onPressed: () => _insertToken('180°C'),
                  ),
                ],
              ),
            ),
            // Structured Metadata chips if present
            if (widget.step.durationSeconds != null ||
                widget.step.temperature != null) ...[
              const SizedBox(height: GastroSpacing.xsValue),
              Wrap(
                spacing: GastroSpacing.xsValue,
                children: [
                  if (widget.step.durationSeconds != null)
                    Chip(
                      avatar: const Icon(Icons.timer_outlined, size: 16),
                      label: Text(
                        DurationFormatter.format(
                          widget.step.durationSeconds!,
                          l10n,
                        ),
                      ),
                      deleteIcon: const Icon(Icons.close_rounded, size: 14),
                      onDeleted: () {
                        widget.onChanged(
                          widget.step.copyWith(durationSeconds: null),
                        );
                      },
                    ),
                  if (widget.step.temperature != null)
                    Chip(
                      avatar: const Icon(Icons.thermostat_outlined, size: 16),
                      label: Text(
                        '${widget.step.temperature!.degrees}°${widget.step.temperature!.unit.name.toUpperCase()}',
                      ),
                      deleteIcon: const Icon(Icons.close_rounded, size: 14),
                      onDeleted: () {
                        widget.onChanged(
                          widget.step.copyWith(temperature: null),
                        );
                      },
                    ),
                ],
              ),
            ],
            if (widget.showPhotoPicker && widget.onPickPhoto != null) ...[
              const SizedBox(height: GastroSpacing.smValue),
              PhotoPickerTile(
                media: widget.step.photo,
                isUploading: widget.photoUploadStatus?.isUploading ?? false,
                uploadProgress: widget.photoUploadStatus?.progress,
                errorMessage:
                    (widget.photoUploadStatus?.isPhotoLimitError ?? false)
                    ? l10n.recipeEditorPhotoCountLimit(
                        RecipeEditorValidation.maxPhotosPerSnapshot,
                      )
                    : widget.photoUploadStatus?.errorFailure?.message(l10n),
                emptyLabel: l10n.recipeEditorAddStepPhoto,
                onPickTap: widget.onPickPhoto!,
                onRemoveTap: widget.onRemovePhoto,
                onRetryTap: widget.onRetryPhoto,
                onAltTextChanged: widget.onPhotoAltTextChanged,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
