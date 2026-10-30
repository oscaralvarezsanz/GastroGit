import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_ext.dart';
import '../../theme/theme_context_ext.dart';

/// Brand search field with pill radius, search prefix icon, 300ms debounce on
/// [onChanged], and clear button when non-empty (ADR-017 §7).
class GgSearchField extends StatefulWidget {
  const GgSearchField({
    required this.hint,
    super.key,
    this.controller,
    this.onChanged,
    this.onClear,
  });

  /// Hint text when empty.
  final String hint;

  /// External text controller.
  final TextEditingController? controller;

  /// Debounced callback invoked 300 ms after the user stops typing.
  final ValueChanged<String>? onChanged;

  /// Callback when the clear button is pressed.
  final VoidCallback? onClear;

  @override
  State<GgSearchField> createState() => _GgSearchFieldState();
}

class _GgSearchFieldState extends State<GgSearchField> {
  late TextEditingController _controller;
  bool _createdInternalController = false;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _controller = widget.controller!;
    } else {
      _controller = TextEditingController();
      _createdInternalController = true;
    }
    _controller.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(covariant GgSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      if (_createdInternalController) {
        _controller.dispose();
        _createdInternalController = false;
      } else {
        _controller.removeListener(_onTextChanged);
      }

      if (widget.controller != null) {
        _controller = widget.controller!;
      } else {
        _controller = TextEditingController();
        _createdInternalController = true;
      }
      _controller.addListener(_onTextChanged);
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _controller.removeListener(_onTextChanged);
    if (_createdInternalController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _onTextChanged() {
    setState(() {});
  }

  void _handleChanged(String value) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      widget.onChanged?.call(value);
    });
  }

  void _handleClear() {
    _controller.clear();
    _debounceTimer?.cancel();
    widget.onClear?.call();
    widget.onChanged?.call('');
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final spacing = context.tokens.spacing;
    final radius = context.tokens.radius;
    final l10n = context.l10n;

    final hasText = _controller.text.isNotEmpty;

    return TextField(
      controller: _controller,
      onChanged: _handleChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: widget.hint,
        prefixIcon: Icon(
          Icons.search_rounded,
          color: cs.onSurfaceVariant,
        ),
        suffixIcon: hasText
            ? IconButton(
                icon: Icon(
                  Icons.clear_rounded,
                  color: cs.onSurfaceVariant,
                ),
                tooltip: l10n.actionClear,
                onPressed: _handleClear,
              )
            : null,
        filled: true,
        fillColor: cs.surface,
        contentPadding: EdgeInsets.symmetric(
          horizontal: spacing.md,
          vertical: spacing.sm,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius.pill),
          borderSide: BorderSide(color: cs.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius.pill),
          borderSide: BorderSide(color: cs.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius.pill),
          borderSide: BorderSide(color: cs.primary, width: 2),
        ),
      ),
    );
  }
}
