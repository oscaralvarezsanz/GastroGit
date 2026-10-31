import 'package:flutter/material.dart';
import '../theme/theme_context_ext.dart';

/// GastroGit monospace address widget displaying owner handle and recipe slug (ADR-017 §1, §8).
class RecipeAddress extends StatelessWidget {
  const RecipeAddress({
    super.key,
    required this.ownerHandle,
    required this.slug,
    this.onOwnerTap,
  });

  final String ownerHandle;
  final String slug;
  final VoidCallback? onOwnerTap;

  @override
  Widget build(BuildContext context) {
    final baseStyle = context.tokens.mono.copyWith(
      fontSize: 13,
      color: context.colors.onSurface,
    );

    if (onOwnerTap == null) {
      return Text(
        '$ownerHandle/$slug',
        style: baseStyle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          label: ownerHandle,
          child: InkWell(
            onTap: onOwnerTap,
            borderRadius: BorderRadius.circular(context.tokens.radius.sm),
            child: Text(
              ownerHandle,
              style: baseStyle.copyWith(
                color: context.colors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        Flexible(
          child: Text(
            '/$slug',
            style: baseStyle.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
