import 'package:flutter/material.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/design_system/components/buttons/gg_icon_button.dart';
import 'package:gastrogit/design_system/components/containers/gg_card.dart';
import 'package:gastrogit/design_system/components/inputs/gg_text_field.dart';
import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/design_system/domain/models/quantity_view.dart';
import 'package:gastrogit/design_system/theme/theme_context_ext.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';
import 'package:gastrogit/features/recipes/domain/services/slug_generators.dart';

/// Grouped unit options mapped to ADR-006 dimensions.
const Map<String, List<String>> kGroupedUnits = {
  'Mass': ['g', 'kg', 'mg'],
  'Volume': ['ml', 'l', 'cl', 'dl', 'tsp', 'tbsp', 'cup'],
  'Count': ['unit', 'pc', 'clove', 'slice', 'pinch'],
  'Unmeasured': ['to_taste'],
};

/// Unit-aware editor row for managing a single recipe ingredient.
class IngredientEditorRow extends StatefulWidget {
  const IngredientEditorRow({
    required this.ingredient,
    required this.onChanged,
    required this.onDelete,
    this.isDuplicateSlug = false,
    this.hasOtherAnchor = false,
    super.key,
  });

  final IngredientView ingredient;
  final ValueChanged<IngredientView> onChanged;
  final VoidCallback onDelete;
  final bool isDuplicateSlug;
  final bool hasOtherAnchor;

  @override
  State<IngredientEditorRow> createState() => _IngredientEditorRowState();
}

class _IngredientEditorRowState extends State<IngredientEditorRow> {
  late final TextEditingController _amountController;
  late final TextEditingController _nameController;
  late final TextEditingController _prepController;

  @override
  void initState() {
    super.initState();
    final amt = widget.ingredient.quantity.amount;
    _amountController = TextEditingController(
      text: amt != null ? _formatAmount(amt) : '',
    );
    _nameController = TextEditingController(text: widget.ingredient.name);
    _prepController = TextEditingController(
      text: widget.ingredient.preparation ?? '',
    );
  }

  @override
  void didUpdateWidget(covariant IngredientEditorRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ingredient != widget.ingredient) {
      final amt = widget.ingredient.quantity.amount;
      final expectedAmt = amt != null ? _formatAmount(amt) : '';
      if (_amountController.text != expectedAmt &&
          double.tryParse(_amountController.text) != amt) {
        _amountController.text = expectedAmt;
      }
      if (_nameController.text != widget.ingredient.name) {
        _nameController.text = widget.ingredient.name;
      }
      final prep = widget.ingredient.preparation ?? '';
      if (_prepController.text != prep) {
        _prepController.text = prep;
      }
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _nameController.dispose();
    _prepController.dispose();
    super.dispose();
  }

  String _formatAmount(double amt) {
    if (amt == amt.roundToDouble()) {
      return amt.toInt().toString();
    }
    return amt.toString();
  }

  void _onAmountChanged(String val) {
    final parsed = double.tryParse(val.trim());
    widget.onChanged(
      widget.ingredient.copyWith(
        quantity: widget.ingredient.quantity.copyWith(amount: parsed),
      ),
    );
  }

  void _onNameChanged(String val) {
    final trimmed = val.trim();
    String slug;
    try {
      slug = trimmed.isNotEmpty
          ? IngredientSlugGenerator.fromName(trimmed)
          : '';
    } catch (_) {
      slug = trimmed.toLowerCase();
    }
    widget.onChanged(widget.ingredient.copyWith(name: val, slug: slug));
  }

  void _onPrepChanged(String val) {
    widget.onChanged(
      widget.ingredient.copyWith(preparation: val.trim().isEmpty ? null : val),
    );
  }

  void _onUnitChanged(String newUnit) {
    final isTaste = newUnit == 'to_taste';
    widget.onChanged(
      widget.ingredient.copyWith(
        quantity: QuantityView(
          amount: isTaste ? null : (widget.ingredient.quantity.amount ?? 100),
          unitCode: newUnit,
        ),
        anchor: isTaste ? false : widget.ingredient.anchor,
      ),
    );
  }

  void _toggleAnchor() {
    if (widget.ingredient.quantity.unitCode == 'to_taste') return;
    final nextAnchor = !widget.ingredient.anchor;
    widget.onChanged(
      widget.ingredient.copyWith(
        anchor: nextAnchor,
        optional: nextAnchor ? false : widget.ingredient.optional,
      ),
    );
  }

  void _toggleOptional() {
    final nextOpt = !widget.ingredient.optional;
    widget.onChanged(
      widget.ingredient.copyWith(
        optional: nextOpt,
        anchor: nextOpt ? false : widget.ingredient.anchor,
      ),
    );
  }

  String _getUnitLabel(BuildContext context, String code) {
    final l10n = context.l10n;
    return switch (code) {
      'g' => l10n.unitG,
      'kg' => l10n.unitKg,
      'mg' => l10n.unitMg,
      'ml' => l10n.unitMl,
      'l' => l10n.unitL,
      'cl' => l10n.unitCl,
      'dl' => l10n.unitDl,
      'tsp' => 'tsp',
      'tbsp' => 'tbsp',
      'cup' => 'cup',
      'unit' => '×',
      'pc' => 'pc',
      'clove' => 'clove',
      'slice' => 'slice',
      'pinch' => 'pinch',
      'to_taste' => l10n.unitToTaste,
      _ => code,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = context.colors;
    final isTaste = widget.ingredient.quantity.unitCode == 'to_taste';

    return Padding(
      padding: const EdgeInsets.only(bottom: GastroSpacing.smValue),
      child: GgCard(
        padding: const EdgeInsets.all(GastroSpacing.smValue),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Amount (hidden / disabled if to_taste)
                if (!isTaste) ...[
                  SizedBox(
                    width: 90,
                    child: GgTextField(
                      label: l10n.recipeEditorAmountHint,
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      onChanged: _onAmountChanged,
                    ),
                  ),
                  const SizedBox(width: GastroSpacing.smValue),
                ],
                // Unit selector
                Expanded(
                  flex: isTaste ? 4 : 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Unit',
                        style: context.text.labelLarge?.copyWith(
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(height: GastroSpacing.xsValue),
                      Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(
                          horizontal: GastroSpacing.smValue,
                        ),
                        decoration: BoxDecoration(
                          color: cs.surface,
                          borderRadius: BorderRadius.circular(
                            context.tokens.radius.sm,
                          ),
                          border: Border.all(color: cs.outlineVariant),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: widget.ingredient.quantity.unitCode,
                            isExpanded: true,
                            icon: const Icon(Icons.keyboard_arrow_down_rounded),
                            onChanged: (val) {
                              if (val != null) _onUnitChanged(val);
                            },
                            items: [
                              for (final entry in kGroupedUnits.entries) ...[
                                for (final u in entry.value)
                                  DropdownMenuItem<String>(
                                    key: ValueKey('unit_item_$u'),
                                    value: u,
                                    child: Text(
                                      '${_getUnitLabel(context, u)} (${entry.key})',
                                      style: context.text.bodyMedium,
                                    ),
                                  ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: GastroSpacing.xsValue),
                // Delete button
                Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: GgIconButton(
                    icon: const Icon(Icons.delete_outline_rounded),
                    tooltip: l10n.recipeEditorDeleteIngredient,
                    semanticLabel: l10n.recipeEditorDeleteIngredient,
                    onPressed: widget.onDelete,
                  ),
                ),
              ],
            ),
            const SizedBox(height: GastroSpacing.smValue),
            // Ingredient Name
            GgTextField(
              label: l10n.recipeEditorIngredientNameHint,
              controller: _nameController,
              hint: 'e.g. Pecorino Romano',
              errorText: widget.isDuplicateSlug
                  ? l10n.recipeEditorValidationDuplicateIngredient(
                      widget.ingredient.name,
                    )
                  : null,
              onChanged: _onNameChanged,
            ),
            const SizedBox(height: GastroSpacing.smValue),
            // Preparation note
            GgTextField(
              label: l10n.recipeEditorPrepNoteHint,
              controller: _prepController,
              hint: 'e.g. finely grated',
              onChanged: _onPrepChanged,
            ),
            const SizedBox(height: GastroSpacing.smValue),
            // Flags: Anchor & Optional
            Wrap(
              spacing: GastroSpacing.smValue,
              runSpacing: GastroSpacing.xsValue,
              children: [
                FilterChip(
                  label: Text(l10n.recipeEditorAnchorChip),
                  selected: widget.ingredient.anchor,
                  onSelected: (!isTaste && !widget.ingredient.optional)
                      ? (_) => _toggleAnchor()
                      : null,
                  selectedColor: cs.tertiaryContainer,
                  checkmarkColor: cs.onTertiaryContainer,
                ),
                FilterChip(
                  label: Text(l10n.recipeEditorOptionalChip),
                  selected: widget.ingredient.optional,
                  onSelected: !widget.ingredient.anchor
                      ? (_) => _toggleOptional()
                      : null,
                  selectedColor: cs.secondaryContainer,
                  checkmarkColor: cs.onSecondaryContainer,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
