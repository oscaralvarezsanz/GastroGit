import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../components/overlays/gg_bottom_sheet.dart';
import '../theme/theme_context_ext.dart';

/// Choice returned by [showPhotoSourceSheet].
enum PhotoSourceChoice { camera, gallery, remove }

/// Displays a bottom sheet for selecting a photo source (Camera + Gallery on
/// mobile, Choose Photo on Web), with an optional Remove action.
Future<PhotoSourceChoice?> showPhotoSourceSheet(
  BuildContext context, {
  bool showRemove = false,
  bool isWeb = kIsWeb,
}) {
  final l10n = AppLocalizations.of(context);
  return showGgBottomSheet<PhotoSourceChoice>(
    context: context,
    title: l10n.mediaSourceSheetTitle,
    builder: (ctx) {
      final cs = ctx.colors;
      final spacing = ctx.tokens.spacing;
      return Padding(
        padding: EdgeInsets.only(bottom: spacing.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!isWeb) ...[
              ListTile(
                leading: Icon(Icons.photo_camera_outlined, color: cs.onSurface),
                title: Text(l10n.mediaSourceCamera),
                onTap: () => Navigator.of(ctx).pop(PhotoSourceChoice.camera),
              ),
              ListTile(
                leading: Icon(
                  Icons.photo_library_outlined,
                  color: cs.onSurface,
                ),
                title: Text(l10n.mediaSourceGallery),
                onTap: () => Navigator.of(ctx).pop(PhotoSourceChoice.gallery),
              ),
            ] else
              ListTile(
                leading: Icon(Icons.upload_file_outlined, color: cs.onSurface),
                title: Text(l10n.mediaSourceChooseFile),
                onTap: () => Navigator.of(ctx).pop(PhotoSourceChoice.gallery),
              ),
            if (showRemove)
              ListTile(
                leading: Icon(Icons.delete_outline_rounded, color: cs.error),
                title: Text(
                  l10n.mediaSourceRemove,
                  style: ctx.text.bodyLarge?.copyWith(color: cs.error),
                ),
                onTap: () => Navigator.of(ctx).pop(PhotoSourceChoice.remove),
              ),
          ],
        ),
      );
    },
  );
}
