import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../components/states/gg_skeleton.dart';
import '../theme/theme_context_ext.dart';
import 'models/media_ref_view.dart';

/// Displays a remote GastroGit media asset with disk caching on mobile,
/// skeleton loading state, accessible semantics, and resilient fallback
/// rendering when the photo is unavailable or deleted.
class GastroNetworkImage extends StatelessWidget {
  const GastroNetworkImage({
    super.key,
    required this.media,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.onTap,
  });

  final MediaRefView media;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final url = media.url?.trim();
    final isUnavailable = url == null || url.isEmpty;
    final trimmedAlt = media.altText?.trim();
    final hasAlt = trimmedAlt != null && trimmedAlt.isNotEmpty;

    final semanticLabel = hasAlt
        ? trimmedAlt
        : (isUnavailable
              ? l10n.mediaUnavailable
              : (onTap != null ? l10n.mediaViewPhoto : null));

    Widget content = isUnavailable
        ? _UnavailablePlaceholder(
            width: width,
            height: height,
            label: l10n.mediaUnavailable,
          )
        : _buildRemoteImage(context, url, l10n.mediaUnavailable);

    if (borderRadius != null) {
      content = ClipRRect(borderRadius: borderRadius!, child: content);
    }

    if (onTap != null) {
      content = Stack(
        fit: StackFit.passthrough,
        children: [
          content,
          Positioned.fill(
            child: Material(
              color: Colors.transparent,
              child: InkWell(borderRadius: borderRadius, onTap: onTap),
            ),
          ),
        ],
      );
    }

    return Semantics(
      label: semanticLabel,
      image: true,
      button: onTap != null,
      onTap: onTap,
      child: ExcludeSemantics(child: content),
    );
  }

  Widget _buildRemoteImage(
    BuildContext context,
    String url,
    String unavailableLabel,
  ) {
    final placeholder = _buildSkeleton();
    final errorFallback = _UnavailablePlaceholder(
      width: width,
      height: height,
      label: unavailableLabel,
    );

    if (!kIsWeb) {
      return CachedNetworkImage(
        imageUrl: url,
        cacheKey: media.mediaId,
        width: width,
        height: height,
        fit: fit,
        placeholder: (context, _) => placeholder,
        errorWidget: (context, _, _) => errorFallback,
      );
    }

    return Image.network(
      url,
      width: width,
      height: height,
      fit: fit,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return placeholder;
      },
      errorBuilder: (context, error, stackTrace) => errorFallback,
    );
  }

  Widget _buildSkeleton() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final effectiveWidth = width != null && width!.isFinite
            ? width!
            : (constraints.hasBoundedWidth ? constraints.maxWidth : 120.0);
        final effectiveHeight = height != null && height!.isFinite
            ? height!
            : (constraints.hasBoundedHeight ? constraints.maxHeight : 120.0);
        return GgSkeleton.box(
          width: effectiveWidth,
          height: effectiveHeight,
          borderRadius: borderRadius,
        );
      },
    );
  }
}

class _UnavailablePlaceholder extends StatelessWidget {
  const _UnavailablePlaceholder({required this.label, this.width, this.height});

  final double? width;
  final double? height;
  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final spacing = context.tokens.spacing;

    return SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(color: cs.surfaceContainerHighest),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact =
                (constraints.hasBoundedWidth && constraints.maxWidth < 96) ||
                (constraints.hasBoundedHeight && constraints.maxHeight < 96);

            final icon = Icon(
              Icons.image_not_supported_outlined,
              size: isCompact ? 20 : 28,
              color: cs.onSurfaceVariant,
            );

            if (isCompact) {
              return Center(child: icon);
            }

            return Center(
              child: Padding(
                padding: EdgeInsets.all(spacing.sm),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    icon,
                    SizedBox(height: spacing.xs),
                    Text(
                      label,
                      style: context.text.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
