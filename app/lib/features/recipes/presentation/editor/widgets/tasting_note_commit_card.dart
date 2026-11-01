import 'package:flutter/material.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/containers/gg_card.dart';
import 'package:gastrogit/design_system/components/inputs/gg_text_field.dart';
import 'package:gastrogit/design_system/theme/theme_context_ext.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';
import 'package:gastrogit/features/recipes/domain/services/tasting_note_message_codec.dart';

/// Two-Prompt Tasting Note & Commit Composer card (ADR-011, ADR-019 §3).
class TastingNoteCommitCard extends StatefulWidget {
  const TastingNoteCommitCard({
    required this.isCreateMode,
    required this.whatChanged,
    required this.tastingNote,
    required this.hasChanges,
    required this.canSubmit,
    required this.isSubmitting,
    required this.onWhatChangedChanged,
    required this.onTastingNoteChanged,
    required this.onSubmit,
    super.key,
  });

  final bool isCreateMode;
  final String whatChanged;
  final String tastingNote;
  final bool hasChanges;
  final bool canSubmit;
  final bool isSubmitting;
  final ValueChanged<String> onWhatChangedChanged;
  final ValueChanged<String> onTastingNoteChanged;
  final VoidCallback onSubmit;

  @override
  State<TastingNoteCommitCard> createState() => _TastingNoteCommitCardState();
}

class _TastingNoteCommitCardState extends State<TastingNoteCommitCard> {
  late final TextEditingController _whatChangedController;
  late final TextEditingController _tastingNoteController;

  @override
  void initState() {
    super.initState();
    _whatChangedController = TextEditingController(text: widget.whatChanged);
    _tastingNoteController = TextEditingController(text: widget.tastingNote);
  }

  @override
  void didUpdateWidget(covariant TastingNoteCommitCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.whatChanged != widget.whatChanged &&
        _whatChangedController.text != widget.whatChanged) {
      _whatChangedController.text = widget.whatChanged;
    }
    if (oldWidget.tastingNote != widget.tastingNote &&
        _tastingNoteController.text != widget.tastingNote) {
      _tastingNoteController.text = widget.tastingNote;
    }
  }

  @override
  void dispose() {
    _whatChangedController.dispose();
    _tastingNoteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = context.colors;

    final remaining = TastingNoteMessageCodec.remainingCharacters(
      whatChanged: widget.whatChanged,
      tastingNote: widget.tastingNote,
    );

    final showNoChangesHelper = !widget.isCreateMode && !widget.hasChanges;

    return GgCard(
      padding: const EdgeInsets.all(GastroSpacing.mdValue),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.recipeEditorStagingSection,
            style: context.text.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: GastroSpacing.mdValue),
          // Prompt 1: What changed?
          GgTextField(
            label: l10n.recipeEditorWhatChangedLabel,
            controller: _whatChangedController,
            hint: l10n.recipeEditorWhatChangedHint,
            onChanged: widget.onWhatChangedChanged,
          ),
          const SizedBox(height: GastroSpacing.mdValue),
          // Prompt 2: Why? / Tasting Note
          GgTextField(
            label: l10n.recipeEditorTastingNoteLabel,
            controller: _tastingNoteController,
            hint: l10n.recipeEditorTastingNoteHint,
            maxLines: 3,
            minLines: 2,
            onChanged: widget.onTastingNoteChanged,
          ),
          const SizedBox(height: GastroSpacing.xsValue),
          // Character counter
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              l10n.recipeEditorCharsRemaining(remaining),
              style: context.text.bodySmall?.copyWith(
                color: remaining < 20 ? cs.error : cs.onSurfaceVariant,
              ),
            ),
          ),
          if (showNoChangesHelper) ...[
            const SizedBox(height: GastroSpacing.smValue),
            Text(
              l10n.recipeEditorNoChangesHelper,
              style: context.text.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          const SizedBox(height: GastroSpacing.mdValue),
          // Primary Submit CTA
          SizedBox(
            width: double.infinity,
            child: GgButton(
              label: widget.isCreateMode
                  ? l10n.recipeEditorCreateRecipe
                  : l10n.recipeEditorRecordIteration,
              isLoading: widget.isSubmitting,
              onPressed: widget.canSubmit ? widget.onSubmit : null,
            ),
          ),
        ],
      ),
    );
  }
}
