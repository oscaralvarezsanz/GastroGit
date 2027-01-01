import 'package:flutter/material.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../components/buttons/gg_button.dart';
import '../components/buttons/gg_icon_button.dart';
import '../components/inputs/gg_text_field.dart';
import '../theme/theme_context_ext.dart';
import 'gastro_network_image.dart';
import 'models/media_ref_view.dart';
import 'photo_lightbox.dart';

/// Reusable photo picker tile supporting empty, uploading, preview, error/retry,
/// remove, and optional accessible caption (`altText`) editing.
class PhotoPickerTile extends StatefulWidget {
  const PhotoPickerTile({
    super.key,
    this.media,
    this.isUploading = false,
    this.uploadProgress,
    this.errorMessage,
    this.showAltTextField = true,
    required this.onPickTap,
    this.onRemoveTap,
    this.onRetryTap,
    this.onAltTextChanged,
    this.emptyLabel,
  });

  static const int maxAltTextLength = 200;

  final MediaRefView? media;
  final bool isUploading;
  final double? uploadProgress;
  final String? errorMessage;
  final bool showAltTextField;
  final VoidCallback onPickTap;
  final VoidCallback? onRemoveTap;
  final VoidCallback? onRetryTap;
  final ValueChanged<String>? onAltTextChanged;
  final String? emptyLabel;

  @override
  State<PhotoPickerTile> createState() => _PhotoPickerTileState();
}

class _PhotoPickerTileState extends State<PhotoPickerTile> {
  late final TextEditingController _altTextController;

  @override
  void initState() {
    super.initState();
    _altTextController = TextEditingController(
      text: widget.media?.altText ?? '',
    );
  }

  @override
  void didUpdateWidget(covariant PhotoPickerTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldAlt = oldWidget.media?.altText ?? '';
    final newAlt = widget.media?.altText ?? '';
    if (oldWidget.media?.mediaId != widget.media?.mediaId ||
        (oldAlt != newAlt && newAlt != _altTextController.text)) {
      _altTextController.value = TextEditingValue(
        text: newAlt,
        selection: TextSelection.collapsed(offset: newAlt.length),
      );
    }
  }

  @override
  void dispose() {
    _altTextController.dispose();
    super.dispose();
  }

  String? _validateAltText(String value, AppLocalizations l10n) {
    if (value.contains('|')) {
      return l10n.mediaPickerAltTextPipeForbidden;
    }
    if (value.length > PhotoPickerTile.maxAltTextLength) {
      return l10n.mediaPickerAltTextTooLong;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasError =
        widget.errorMessage != null && widget.errorMessage!.isNotEmpty;

    if (widget.isUploading) {
      return _buildUploadingState(context, l10n);
    }

    if (widget.media == null && !hasError) {
      return _buildEmptyState(context, l10n);
    }

    final spacing = context.tokens.spacing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.media != null) ...[
          _buildPreviewState(context, l10n, widget.media!),
          if (hasError) SizedBox(height: spacing.sm),
        ],
        if (hasError) _buildErrorCard(context, l10n, widget.errorMessage!),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context, AppLocalizations l10n) {
    final cs = context.colors;
    final spacing = context.tokens.spacing;
    final radius = context.tokens.radius;
    final label = widget.emptyLabel ?? l10n.mediaPickerAddPhoto;

    return Semantics(
      button: true,
      label: label,
      onTap: widget.onPickTap,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onPickTap,
          borderRadius: radius.mdBorder,
          child: Container(
            constraints: const BoxConstraints(minHeight: 120),
            padding: EdgeInsets.all(spacing.lg),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
              borderRadius: radius.mdBorder,
              border: Border.all(color: cs.outlineVariant),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.add_a_photo_outlined,
                  size: 28,
                  color: cs.onSurfaceVariant,
                ),
                SizedBox(height: spacing.sm),
                Text(
                  label,
                  style: context.text.labelLarge?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUploadingState(BuildContext context, AppLocalizations l10n) {
    final cs = context.colors;
    final spacing = context.tokens.spacing;
    final radius = context.tokens.radius;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final clampedProgress = widget.uploadProgress?.clamp(0.0, 1.0);
    final statusText = clampedProgress != null
        ? l10n.mediaPickerUploadingProgress((clampedProgress * 100).round())
        : l10n.mediaPickerUploading;

    return Semantics(
      liveRegion: true,
      label: statusText,
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 120),
        padding: EdgeInsets.all(spacing.lg),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
          borderRadius: radius.mdBorder,
          border: Border.all(color: cs.outlineVariant),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              statusText,
              style: context.text.bodyMedium?.copyWith(
                color: cs.onSurface,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: spacing.sm),
            ClipRRect(
              borderRadius: radius.pillBorder,
              child: LinearProgressIndicator(
                value: clampedProgress ?? (disableAnimations ? 0.5 : null),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewState(
    BuildContext context,
    AppLocalizations l10n,
    MediaRefView media,
  ) {
    final spacing = context.tokens.spacing;
    final radius = context.tokens.radius;
    final altTextError = _validateAltText(_altTextController.text, l10n);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        GastroNetworkImage(
          media: media,
          width: double.infinity,
          height: 180,
          fit: BoxFit.cover,
          borderRadius: radius.mdBorder,
          onTap: () => PhotoLightbox.show(context, media: media),
        ),
        SizedBox(height: spacing.sm),
        Wrap(
          spacing: spacing.sm,
          runSpacing: spacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            GgButton(
              label: l10n.mediaPickerReplacePhoto,
              variant: GgButtonVariant.secondary,
              icon: const Icon(Icons.photo_library_outlined, size: 18),
              onPressed: widget.onPickTap,
            ),
            if (widget.onRemoveTap != null)
              GgIconButton(
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: context.colors.error,
                ),
                semanticLabel: l10n.mediaPickerRemovePhoto,
                onPressed: widget.onRemoveTap,
              ),
          ],
        ),
        if (widget.showAltTextField) ...[
          SizedBox(height: spacing.sm),
          GgTextField(
            label: l10n.mediaPickerAltTextLabel,
            hint: l10n.mediaPickerAltTextHint,
            controller: _altTextController,
            maxLength: PhotoPickerTile.maxAltTextLength,
            maxLines: 2,
            minLines: 1,
            errorText: altTextError,
            onChanged: (value) {
              setState(() {});
              widget.onAltTextChanged?.call(value);
            },
          ),
        ],
      ],
    );
  }

  Widget _buildErrorCard(
    BuildContext context,
    AppLocalizations l10n,
    String message,
  ) {
    final cs = context.colors;
    final spacing = context.tokens.spacing;
    final radius = context.tokens.radius;

    return Container(
      padding: EdgeInsets.all(spacing.md),
      decoration: BoxDecoration(
        color: cs.errorContainer.withValues(alpha: 0.38),
        borderRadius: radius.mdBorder,
        border: Border.all(color: cs.error),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(Icons.error_outline_rounded, color: cs.error, size: 20),
              SizedBox(width: spacing.sm),
              Expanded(
                child: Text(
                  message,
                  style: context.text.bodySmall?.copyWith(color: cs.error),
                ),
              ),
            ],
          ),
          if (widget.onRetryTap != null ||
              (widget.media == null && widget.onRemoveTap != null)) ...[
            SizedBox(height: spacing.sm),
            Wrap(
              spacing: spacing.sm,
              runSpacing: spacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (widget.onRetryTap != null)
                  GgButton(
                    label: l10n.actionRetry,
                    variant: GgButtonVariant.secondary,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    onPressed: widget.onRetryTap,
                  ),
                if (widget.media == null && widget.onRemoveTap != null)
                  GgIconButton(
                    icon: Icon(Icons.delete_outline_rounded, color: cs.error),
                    semanticLabel: l10n.mediaPickerRemovePhoto,
                    onPressed: widget.onRemoveTap,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
