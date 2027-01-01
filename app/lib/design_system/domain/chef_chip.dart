import 'package:flutter/material.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../components/containers/gg_avatar.dart';
import '../theme/theme_context_ext.dart';
import 'models/media_ref_view.dart';

/// GastroGit chip displaying recipe chef avatar and display name/handle (ADR-014, ADR-017 §8).
class ChefChip extends StatelessWidget {
  const ChefChip({
    super.key,
    this.handle,
    this.displayName,
    this.avatar,
    this.onTap,
  });

  final String? handle;
  final String? displayName;
  final MediaRefView? avatar;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDeleted = handle == null || handle!.trim().isEmpty;

    final nameText = isDeleted
        ? l10n.deletedChef
        : (displayName?.trim().isNotEmpty == true
              ? displayName!.trim()
              : '@${handle!.trim()}');

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GgAvatar(
          name: isDeleted ? '?' : (displayName ?? handle ?? ''),
          seed: isDeleted ? 'deleted' : (handle ?? displayName ?? 'chef'),
          size: 32.0,
          imageUrl: isDeleted ? null : avatar?.url,
          cacheKey: isDeleted ? null : avatar?.mediaId,
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            nameText,
            style: context.text.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
              color: isDeleted
                  ? context.colors.onSurfaceVariant
                  : context.colors.onSurface,
              fontStyle: isDeleted ? FontStyle.italic : FontStyle.normal,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    return Semantics(
      button: onTap != null,
      container: true,
      child: Material(
        color: Colors.transparent,
        child: onTap != null
            ? InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(context.tokens.radius.pill),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  child: content,
                ),
              )
            : content,
      ),
    );
  }
}
