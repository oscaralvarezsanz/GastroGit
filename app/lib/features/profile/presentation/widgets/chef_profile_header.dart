import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/containers/gg_avatar.dart';
import 'package:gastrogit/design_system/components/containers/gg_card.dart';
import 'package:gastrogit/design_system/theme/theme_context_ext.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';
import 'package:gastrogit/design_system/tokens/gastro_typography.dart';
import 'package:gastrogit/features/profile/domain/chef_profile.dart';

/// Warm surface header card displaying a chef's avatar, identity, joined date,
/// and contextual actions (ADR-014, ADR-017 §7, ADR-019).
class ChefProfileHeader extends StatelessWidget {
  const ChefProfileHeader({
    required this.profile,
    required this.isOwnProfile,
    this.onSettingsTap,
    this.onNewRecipeTap,
    this.recipeCount,
    super.key,
  });

  /// The chef domain profile model.
  final ChefProfile profile;

  /// Whether this is the profile of the currently signed-in user.
  final bool isOwnProfile;

  /// Callback when the settings button is pressed (own profile only).
  final VoidCallback? onSettingsTap;

  /// Callback when the new recipe button is pressed (own profile only).
  final VoidCallback? onNewRecipeTap;

  /// Optional count of recipes owned by this chef.
  final int? recipeCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l10n = context.l10n;
    final tokens = context.tokens;
    final locale = Localizations.localeOf(context).toString();

    final effectiveDisplayName =
        (profile.displayName != null && profile.displayName!.trim().isNotEmpty)
        ? profile.displayName!.trim()
        : profile.handle;

    final joinedDateFormatted = DateFormat.yMMMM(
      locale,
    ).format(profile.createdAt);

    return GgCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GgAvatar(
                name: effectiveDisplayName,
                seed: profile.handle,
                size: 56,
              ),
              const SizedBox(width: GastroSpacing.mdValue),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      effectiveDisplayName,
                      style: theme.textTheme.headlineMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: GastroSpacing.xsValue),
                    InkWell(
                      borderRadius: BorderRadius.circular(tokens.radius.sm),
                      onTap: () async {
                        await Clipboard.setData(
                          ClipboardData(text: '@${profile.handle}'),
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                l10n.profileCopyHandleSuccess(profile.handle),
                              ),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        }
                      },
                      child: Tooltip(
                        message: l10n.profileCopyHandleTooltip,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: 48.0,
                            minWidth: 48.0,
                          ),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '@${profile.handle}',
                                  style: GastroTypography.mono.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(width: GastroSpacing.xsValue),
                                Icon(
                                  Icons.copy_rounded,
                                  size: 14,
                                  color: cs.onSurfaceVariant,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: GastroSpacing.xsValue),
                    Text(
                      l10n.profileCookingSince(joinedDateFormatted),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (isOwnProfile) ...[
            const SizedBox(height: GastroSpacing.lgValue),
            Wrap(
              spacing: GastroSpacing.mdValue,
              runSpacing: GastroSpacing.smValue,
              children: [
                GgButton(
                  label: l10n.actionNewRecipe,
                  variant: GgButtonVariant.primary,
                  icon: const Icon(Icons.add_rounded),
                  onPressed: onNewRecipeTap,
                ),
                GgButton(
                  label: l10n.settingsTitle,
                  variant: GgButtonVariant.secondary,
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: onSettingsTap,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
