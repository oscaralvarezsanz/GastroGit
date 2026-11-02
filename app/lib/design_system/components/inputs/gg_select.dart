import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/theme_context_ext.dart';
import '../../tokens/gastro_breakpoints.dart';
import '../../tokens/gastro_elevation.dart';
import '../../tokens/gastro_motion.dart';
import '../overlays/gg_bottom_sheet.dart';

/// Single item model for [GgSelect].
class GgSelectItem<T> {
  const GgSelectItem({
    required this.value,
    required this.label,
    this.category,
    this.subtitle,
    this.leading,
    this.semanticLabel,
  });

  /// The value represented by this item.
  final T value;

  /// Display text label.
  final String label;

  /// Optional category grouping header (e.g. 'Mass', 'Volume').
  final String? category;

  /// Optional secondary descriptive text.
  final String? subtitle;

  /// Optional leading widget or icon.
  final Widget? leading;

  /// Optional accessibility label.
  final String? semanticLabel;
}

/// Brand dropdown selector featuring an anchored floating popover with search
/// filtering, collision detection, and mobile bottom-sheet fallback (ADR-017 §7).
class GgSelect<T> extends StatefulWidget {
  const GgSelect({
    required this.items,
    this.selectedValue,
    this.onChanged,
    this.label,
    this.hint,
    this.searchable = false,
    this.enabled = true,
    this.errorText,
    super.key,
  });

  /// The available items in the dropdown.
  final List<GgSelectItem<T>> items;

  /// Currently selected value (null renders [hint]).
  final T? selectedValue;

  /// Callback fired when an item is selected.
  final ValueChanged<T>? onChanged;

  /// Static label displayed above the field.
  final String? label;

  /// Placeholder text when [selectedValue] is null.
  final String? hint;

  /// Whether to display a search filtering field in the options list.
  final bool searchable;

  /// Whether the select field is interactive.
  final bool enabled;

  /// Optional error message displayed below the field.
  final String? errorText;

  @override
  State<GgSelect<T>> createState() => _GgSelectState<T>();
}

class _GgSelectState<T> extends State<GgSelect<T>> {
  final LayerLink _layerLink = LayerLink();
  final OverlayPortalController _portalController = OverlayPortalController();

  bool _openAbove = false;
  double _popoverWidth = 240.0;
  double _popoverLeftOffset = 0.0;

  bool get _isOpen => _portalController.isShowing;

  GgSelectItem<T>? _findSelectedItem() {
    if (widget.selectedValue == null) return null;
    for (final item in widget.items) {
      if (item.value == widget.selectedValue) return item;
    }
    return null;
  }

  void _toggleDropdown() {
    if (!widget.enabled) return;

    if (WindowSize.of(context) == WindowSize.compact) {
      _openBottomSheet();
      return;
    }

    if (_isOpen) {
      _closeDropdown();
    } else {
      _calculateGeometry();
      _portalController.show();
      setState(() {});
    }
  }

  void _closeDropdown() {
    if (_isOpen) {
      _portalController.hide();
      if (mounted) {
        setState(() {});
      }
    }
  }

  void _calculateGeometry() {
    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null || !renderBox.hasSize) return;

    final triggerSize = renderBox.size;
    final triggerPosition = renderBox.localToGlobal(Offset.zero);
    final mediaQuery = MediaQuery.of(context);
    final viewportHeight = mediaQuery.size.height;
    final viewportWidth = mediaQuery.size.width;

    final spaceBelow =
        viewportHeight - (triggerPosition.dy + triggerSize.height);
    final spaceAbove = triggerPosition.dy;

    _openAbove = spaceBelow < 240.0 && spaceAbove > spaceBelow;
    _popoverWidth = triggerSize.width.clamp(240.0, 360.0);

    if (triggerPosition.dx + _popoverWidth > viewportWidth - 16) {
      _popoverLeftOffset =
          (viewportWidth - 16) - (triggerPosition.dx + _popoverWidth);
    } else {
      _popoverLeftOffset = 0.0;
    }
  }

  void _onItemSelected(T value) {
    _closeDropdown();
    widget.onChanged?.call(value);
  }

  void _openBottomSheet() {
    final title = widget.label ?? widget.hint ?? 'Select';
    showGgBottomSheet<T>(
      context: context,
      title: title,
      isScrollControlled: true,
      builder: (sheetContext) {
        return _GgSelectSheetContent<T>(
          items: widget.items,
          selectedValue: widget.selectedValue,
          searchable: widget.searchable,
          onSelected: (val) {
            Navigator.of(sheetContext).pop();
            widget.onChanged?.call(val);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final spacing = context.tokens.spacing;
    final radius = context.tokens.radius;
    final motion = GastroMotion.of(context);
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;

    final selectedItem = _findSelectedItem();
    final displayText = selectedItem?.label ?? widget.selectedValue?.toString();

    return CompositedTransformTarget(
      link: _layerLink,
      child: OverlayPortal(
        controller: _portalController,
        overlayChildBuilder: (overlayContext) => _buildFloatingOverlay(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.label != null) ...[
              Text(
                widget.label!,
                style: context.text.labelLarge?.copyWith(
                  color: hasError
                      ? cs.error
                      : (widget.enabled ? cs.onSurface : cs.onSurfaceVariant),
                ),
              ),
              SizedBox(height: spacing.xs),
            ],
            Semantics(
              button: true,
              enabled: widget.enabled,
              label: widget.label ?? widget.hint,
              value: displayText ?? widget.hint,
              child: InkWell(
                onTap: widget.enabled ? _toggleDropdown : null,
                borderRadius: BorderRadius.circular(radius.sm),
                child: Container(
                  height: 48,
                  padding: EdgeInsets.symmetric(horizontal: spacing.md),
                  decoration: BoxDecoration(
                    color: widget.enabled
                        ? cs.surface
                        : cs.surfaceContainerHighest.withValues(alpha: 0.38),
                    borderRadius: BorderRadius.circular(radius.sm),
                    border: Border.all(
                      color: hasError
                          ? cs.error
                          : (_isOpen ? cs.primary : cs.outlineVariant),
                      width: _isOpen ? 2.0 : 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      if (selectedItem?.leading != null) ...[
                        selectedItem!.leading!,
                        SizedBox(width: spacing.xs),
                      ],
                      Expanded(
                        child: Text(
                          displayText ?? widget.hint ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodyMedium?.copyWith(
                            color: displayText != null
                                ? (widget.enabled
                                      ? cs.onSurface
                                      : cs.onSurfaceVariant.withValues(
                                          alpha: 0.38,
                                        ))
                                : cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                      AnimatedRotation(
                        turns: _isOpen ? 0.5 : 0.0,
                        duration: motion.fast,
                        curve: motion.enter,
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: _isOpen ? cs.primary : cs.onSurfaceVariant,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (hasError) ...[
              SizedBox(height: spacing.xxs),
              Row(
                children: [
                  Icon(Icons.error_outline_rounded, size: 16, color: cs.error),
                  SizedBox(width: spacing.xxs),
                  Expanded(
                    child: Text(
                      widget.errorText!,
                      style: context.text.bodySmall?.copyWith(color: cs.error),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingOverlay(BuildContext rootContext) {
    final cs = rootContext.colors;
    final radius = rootContext.tokens.radius;
    final isDark = Theme.of(rootContext).brightness == Brightness.dark;

    final targetAnchor = _openAbove ? Alignment.topLeft : Alignment.bottomLeft;
    final followerAnchor = _openAbove
        ? Alignment.bottomLeft
        : Alignment.topLeft;
    final verticalOffset = _openAbove ? -6.0 : 6.0;

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: _closeDropdown,
          ),
        ),
        CompositedTransformFollower(
          link: _layerLink,
          targetAnchor: targetAnchor,
          followerAnchor: followerAnchor,
          offset: Offset(_popoverLeftOffset, verticalOffset),
          showWhenUnlinked: false,
          child: CallbackShortcuts(
            bindings: <ShortcutActivator, VoidCallback>{
              const SingleActivator(LogicalKeyboardKey.escape): _closeDropdown,
            },
            child: Focus(
              autofocus: true,
              child: Material(
                elevation: 0,
                color: Colors.transparent,
                child: Container(
                  width: _popoverWidth,
                  constraints: const BoxConstraints(maxHeight: 280),
                  decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(radius.md),
                    border: Border.all(color: cs.outlineVariant),
                    boxShadow: isDark
                        ? GastroElevation.darkLevel2
                        : GastroElevation.lightLevel2,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(radius.md),
                    child: _GgSelectMenuContent<T>(
                      items: widget.items,
                      selectedValue: widget.selectedValue,
                      searchable: widget.searchable,
                      onSelected: _onItemSelected,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GgSelectMenuContent<T> extends StatefulWidget {
  const _GgSelectMenuContent({
    required this.items,
    required this.selectedValue,
    required this.searchable,
    required this.onSelected,
    super.key,
  });

  final List<GgSelectItem<T>> items;
  final T? selectedValue;
  final bool searchable;
  final ValueChanged<T> onSelected;

  @override
  State<_GgSelectMenuContent<T>> createState() =>
      _GgSelectMenuContentState<T>();
}

class _GgSelectMenuContentState<T> extends State<_GgSelectMenuContent<T>> {
  String _query = '';

  List<GgSelectItem<T>> get _filteredItems {
    if (_query.trim().isEmpty) return widget.items;
    final q = _query.toLowerCase();
    return widget.items.where((i) {
      final inLabel = i.label.toLowerCase().contains(q);
      final inSub = i.subtitle?.toLowerCase().contains(q) ?? false;
      final inCat = i.category?.toLowerCase().contains(q) ?? false;
      return inLabel || inSub || inCat;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final spacing = context.tokens.spacing;
    final filtered = _filteredItems;

    // Group items preserving first-seen category order
    final grouped = <String?, List<GgSelectItem<T>>>{};
    for (final item in filtered) {
      grouped.putIfAbsent(item.category, () => []).add(item);
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.searchable)
          Padding(
            padding: EdgeInsets.all(spacing.xs),
            child: TextField(
              autofocus: true,
              style: context.text.bodyMedium,
              decoration: InputDecoration(
                hintText: 'Search...',
                isDense: true,
                filled: true,
                fillColor: cs.surfaceVariant.withValues(alpha: 0.35),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  size: 18,
                  color: cs.onSurfaceVariant,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(context.tokens.radius.sm),
                  borderSide: BorderSide(color: cs.outlineVariant),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(context.tokens.radius.sm),
                  borderSide: BorderSide(color: cs.outlineVariant),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(context.tokens.radius.sm),
                  borderSide: BorderSide(color: cs.primary, width: 1.5),
                ),
              ),
              onChanged: (val) => setState(() => _query = val),
            ),
          ),
        if (filtered.isEmpty)
          Padding(
            padding: EdgeInsets.all(spacing.lg),
            child: Center(
              child: Text(
                'No options found',
                style: context.text.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: EdgeInsets.symmetric(vertical: spacing.xs),
              children: [
                for (final entry in grouped.entries) ...[
                  if (entry.key != null && entry.key!.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        spacing.md,
                        spacing.xs,
                        spacing.md,
                        spacing.xxs,
                      ),
                      child: Text(
                        entry.key!,
                        style: context.text.labelSmall?.copyWith(
                          color: cs.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  for (final item in entry.value)
                    _ItemTile<T>(
                      key: ValueKey('gg_select_item_${item.value}'),
                      item: item,
                      isSelected: item.value == widget.selectedValue,
                      onTap: () => widget.onSelected(item.value),
                    ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _GgSelectSheetContent<T> extends StatefulWidget {
  const _GgSelectSheetContent({
    required this.items,
    required this.selectedValue,
    required this.searchable,
    required this.onSelected,
    super.key,
  });

  final List<GgSelectItem<T>> items;
  final T? selectedValue;
  final bool searchable;
  final ValueChanged<T> onSelected;

  @override
  State<_GgSelectSheetContent<T>> createState() =>
      _GgSelectSheetContentState<T>();
}

class _GgSelectSheetContentState<T> extends State<_GgSelectSheetContent<T>> {
  String _query = '';

  List<GgSelectItem<T>> get _filteredItems {
    if (_query.trim().isEmpty) return widget.items;
    final q = _query.toLowerCase();
    return widget.items.where((i) {
      final inLabel = i.label.toLowerCase().contains(q);
      final inSub = i.subtitle?.toLowerCase().contains(q) ?? false;
      final inCat = i.category?.toLowerCase().contains(q) ?? false;
      return inLabel || inSub || inCat;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final spacing = context.tokens.spacing;
    final filtered = _filteredItems;

    final grouped = <String?, List<GgSelectItem<T>>>{};
    for (final item in filtered) {
      grouped.putIfAbsent(item.category, () => []).add(item);
    }

    final viewInsets = MediaQuery.viewInsetsOf(context);
    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.searchable)
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: spacing.md,
                  vertical: spacing.xs,
                ),
                child: TextField(
                  autofocus: false,
                  style: context.text.bodyMedium,
                  decoration: InputDecoration(
                    hintText: 'Search...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    filled: true,
                    fillColor: cs.surfaceVariant.withValues(alpha: 0.35),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        context.tokens.radius.sm,
                      ),
                      borderSide: BorderSide(color: cs.outlineVariant),
                    ),
                  ),
                  onChanged: (val) => setState(() => _query = val),
                ),
              ),
            if (filtered.isEmpty)
              Padding(
                padding: EdgeInsets.all(spacing.xl),
                child: Text(
                  'No options found',
                  style: context.text.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: EdgeInsets.symmetric(vertical: spacing.xs),
                  children: [
                    for (final entry in grouped.entries) ...[
                      if (entry.key != null && entry.key!.isNotEmpty)
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            spacing.lg,
                            spacing.sm,
                            spacing.lg,
                            spacing.xxs,
                          ),
                          child: Text(
                            entry.key!,
                            style: context.text.labelSmall?.copyWith(
                              color: cs.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      for (final item in entry.value)
                        _ItemTile<T>(
                          key: ValueKey('gg_select_item_${item.value}'),
                          item: item,
                          isSelected: item.value == widget.selectedValue,
                          onTap: () => widget.onSelected(item.value),
                        ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ItemTile<T> extends StatelessWidget {
  const _ItemTile({
    required this.item,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final GgSelectItem<T> item;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final spacing = context.tokens.spacing;

    return Semantics(
      button: true,
      selected: isSelected,
      label: item.semanticLabel ?? item.label,
      child: Material(
        color: isSelected
            ? cs.primary.withValues(alpha: 0.08)
            : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: EdgeInsets.symmetric(
              horizontal: spacing.md,
              vertical: spacing.xs,
            ),
            child: Row(
              children: [
                if (item.leading != null) ...[
                  item.leading!,
                  SizedBox(width: spacing.xs),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        item.label,
                        style: context.text.bodyMedium?.copyWith(
                          color: isSelected ? cs.primary : cs.onSurface,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                      if (item.subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          item.subtitle!,
                          style: context.text.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (isSelected)
                  Icon(Icons.check_rounded, color: cs.primary, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
