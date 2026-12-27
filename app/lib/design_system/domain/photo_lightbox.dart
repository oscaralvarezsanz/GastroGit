import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../components/buttons/gg_icon_button.dart';
import '../theme/theme_context_ext.dart';
import '../tokens/gastro_colors.dart';
import '../tokens/gastro_motion.dart';
import 'gastro_network_image.dart';
import 'models/media_ref_view.dart';

/// Full-screen zoomable photo viewer with optional caption bar and close button.
class PhotoLightbox extends StatelessWidget {
  const PhotoLightbox({super.key, required this.media});

  final MediaRefView media;

  /// Opens [PhotoLightbox] as a full-screen dismissible modal overlay.
  static Future<void> show(
    BuildContext context, {
    required MediaRefView media,
  }) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: GastroColors.dark.background.withValues(alpha: 0.94),
      transitionDuration: reduceMotion
          ? Duration.zero
          : GastroMotion.standard.base,
      pageBuilder: (ctx, animation, secondaryAnimation) =>
          PhotoLightbox(media: media),
      transitionBuilder: (ctx, animation, secondaryAnimation, child) {
        if (reduceMotion) return child;
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.tokens.spacing;
    final caption = media.altText?.trim();
    final hasCaption = caption != null && caption.isNotEmpty;

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.escape): () {
          Navigator.of(context).maybePop();
        },
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: GastroColors.dark.background,
          body: Stack(
            fit: StackFit.expand,
            children: [
              InteractiveViewer(
                minScale: 1.0,
                maxScale: 4.0,
                child: Center(
                  child: GastroNetworkImage(media: media, fit: BoxFit.contain),
                ),
              ),
              Positioned(
                top: 0,
                right: 0,
                child: SafeArea(
                  child: Padding(
                    padding: EdgeInsets.all(spacing.sm),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: GastroColors.dark.surface.withValues(
                          alpha: 0.72,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: GgIconButton(
                        icon: Icon(
                          Icons.close_rounded,
                          color: GastroColors.dark.onSurface,
                        ),
                        semanticLabel: l10n.mediaLightboxClose,
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ),
                  ),
                ),
              ),
              if (hasCaption)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: GastroColors.dark.surface.withValues(alpha: 0.84),
                    ),
                    child: SafeArea(
                      top: false,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: spacing.lg,
                          vertical: spacing.md,
                        ),
                        child: Text(
                          caption,
                          style: context.text.bodyMedium?.copyWith(
                            color: GastroColors.dark.onSurface,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
