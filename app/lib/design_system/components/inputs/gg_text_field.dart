import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_ext.dart';
import '../../theme/theme_context_ext.dart';

/// Brand text field component with static label above the input, token styling,
/// optional monospace font, and password obscure toggle (ADR-017 §7).
class GgTextField extends StatefulWidget {
  const GgTextField({
    required this.label,
    super.key,
    this.controller,
    this.hint,
    this.helper,
    this.errorText,
    this.obscure = false,
    this.prefixIcon,
    this.textInputAction,
    this.keyboardType,
    this.autofillHints,
    this.onSubmitted,
    this.maxLength,
    this.maxLines = 1,
    this.minLines,
    this.monospace = false,
    this.enabled = true,
    this.onChanged,
  });

  /// Static label displayed above the field.
  final String label;

  /// Text editing controller.
  final TextEditingController? controller;

  /// Optional hint text inside the field.
  final String? hint;

  /// Optional helper text below the field.
  final String? helper;

  /// Error message. When provided, renders with error styling and an error icon.
  final String? errorText;

  /// Whether this field masks input (e.g. for passwords) and provides a Show/Hide toggle.
  final bool obscure;

  /// Optional leading icon widget.
  final Widget? prefixIcon;

  /// Text input action (e.g. next, done).
  final TextInputAction? textInputAction;

  /// Keyboard type (e.g. email, phone, number).
  final TextInputType? keyboardType;

  /// Autofill hints.
  final Iterable<String>? autofillHints;

  /// Callback when submitted.
  final ValueChanged<String>? onSubmitted;

  /// Maximum characters allowed.
  final int? maxLength;

  /// Maximum lines for multiline input. Defaults to 1.
  final int? maxLines;

  /// Minimum lines for multiline input.
  final int? minLines;

  /// Whether to format input text in monospace (`tokens.mono`).
  final bool monospace;

  /// Whether the input is enabled.
  final bool enabled;

  /// Callback when input changes.
  final ValueChanged<String>? onChanged;

  @override
  State<GgTextField> createState() => _GgTextFieldState();
}

class _GgTextFieldState extends State<GgTextField> {
  late bool _obscured;

  @override
  void initState() {
    super.initState();
    _obscured = widget.obscure;
  }

  @override
  void didUpdateWidget(covariant GgTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.obscure != widget.obscure) {
      _obscured = widget.obscure;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final spacing = context.tokens.spacing;
    final radius = context.tokens.radius;
    final l10n = context.l10n;

    final effectiveTextStyle = widget.monospace
        ? context.tokens.mono
        : context.text.bodyMedium;

    Widget? suffix;
    if (widget.obscure) {
      final tooltip = _obscured ? l10n.showPassword : l10n.hidePassword;
      suffix = IconButton(
        icon: Icon(
          _obscured ? Icons.visibility_rounded : Icons.visibility_off_rounded,
          color: cs.onSurfaceVariant,
        ),
        tooltip: tooltip,
        onPressed: () {
          setState(() {
            _obscured = !_obscured;
          });
        },
      );
    }

    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label.isNotEmpty) ...[
          Text(
            widget.label,
            style: context.text.labelLarge?.copyWith(
              color: hasError ? cs.error : cs.onSurface,
            ),
          ),
          SizedBox(height: spacing.xs),
        ],
        TextField(
          controller: widget.controller,
          enabled: widget.enabled,
          obscureText: _obscured,
          style: effectiveTextStyle,
          textInputAction: widget.textInputAction,
          keyboardType: widget.keyboardType,
          autofillHints: widget.autofillHints,
          onSubmitted: widget.onSubmitted,
          onChanged: widget.onChanged,
          maxLength: widget.maxLength,
          maxLines: _obscured ? 1 : widget.maxLines,
          minLines: widget.minLines,
          decoration: InputDecoration(
            hintText: widget.hint,
            helperText: hasError ? null : widget.helper,
            prefixIcon: widget.prefixIcon,
            suffixIcon: suffix,
            filled: true,
            fillColor: widget.enabled
                ? cs.surface
                : cs.surfaceContainerHighest.withValues(alpha: 0.38),
            contentPadding: EdgeInsets.symmetric(
              horizontal: spacing.md,
              vertical: spacing.sm,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(radius.sm),
              borderSide: BorderSide(
                color: hasError ? cs.error : cs.outlineVariant,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(radius.sm),
              borderSide: BorderSide(
                color: hasError ? cs.error : cs.outlineVariant,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(radius.sm),
              borderSide: BorderSide(
                color: hasError ? cs.error : cs.primary,
                width: 2,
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
    );
  }
}
