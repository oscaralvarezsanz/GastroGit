import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:gastrogit/core/errors/app_failure_l10n.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/containers/gg_avatar.dart';
import 'package:gastrogit/design_system/components/containers/gg_card.dart';
import 'package:gastrogit/design_system/components/feedback/gg_snackbar.dart';
import 'package:gastrogit/design_system/components/gg_tone.dart';
import 'package:gastrogit/design_system/domain/photo_source_sheet.dart';
import 'package:gastrogit/design_system/theme/theme_context_ext.dart';
import 'package:gastrogit/design_system/tokens/gastro_colors.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';
import 'package:gastrogit/design_system/tokens/gastro_typography.dart';
import 'package:gastrogit/features/profile/domain/chef_profile.dart';
import 'package:gastrogit/features/profile/presentation/chef_profile_controller.dart';

/// Opens the photo source sheet to upload, replace, or remove the signed-in
/// chef's avatar, updating [chefProfileControllerProvider] and showing
/// localized feedback snackbars.
Future<void> showEditChefAvatarSheet(
  BuildContext context,
  WidgetRef ref, {
  required String? controllerHandle,
  required bool hasExistingAvatar,
  ImagePicker? imagePicker,
}) async {
  final l10n = context.l10n;
  final choice = await showPhotoSourceSheet(
    context,
    showRemove: hasExistingAvatar,
  );
  if (!context.mounted || choice == null) return;

  if (choice == PhotoSourceChoice.remove) {
    final controller = ref.read(
      chefProfileControllerProvider(controllerHandle).notifier,
    );
    final result = await controller.removeAvatar();
    if (!context.mounted || result == null) return;
    result.when(
      ok: (_) => showGgSnackbar(
        context,
        message: l10n.profileAvatarRemovedSuccess,
        tone: GgTone.success,
      ),
      err: (failure) => showGgSnackbar(
        context,
        message: failure.message(l10n),
        tone: GgTone.error,
      ),
    );
    return;
  }

  final source = choice == PhotoSourceChoice.camera
      ? ImageSource.camera
      : ImageSource.gallery;
  final picker = imagePicker ?? ImagePicker();

  try {
    final file = await picker.pickImage(source: source);
    if (!context.mounted || file == null) return;
    final bytes = await file.readAsBytes();
    if (!context.mounted) return;
    final controller = ref.read(
      chefProfileControllerProvider(controllerHandle).notifier,
    );
    final result = await controller.uploadAvatar(bytes);
    if (!context.mounted || result == null) return;
    result.when(
      ok: (_) => showGgSnackbar(
        context,
        message: l10n.profileAvatarUpdatedSuccess,
        tone: GgTone.success,
      ),
      err: (failure) => showGgSnackbar(
        context,
        message: failure.message(l10n),
        tone: GgTone.error,
      ),
    );
  } on PlatformException catch (error) {
    if (!context.mounted) return;
    final message = switch (error.code) {
      'camera_access_denied' => l10n.recipeEditorCameraPermissionDenied,
      'photo_access_denied' => l10n.recipeEditorPhotoLibraryPermissionDenied,
      _ => l10n.recipeEditorPhotoPickFailed,
    };
    showGgSnackbar(context, message: message, tone: GgTone.warning);
  } catch (_) {
    if (!context.mounted) return;
    showGgSnackbar(
      context,
      message: l10n.recipeEditorPhotoPickFailed,
      tone: GgTone.warning,
    );
  }
}

/// Warm surface header card displaying a chef's avatar, identity, joined date,
/// and contextual actions (ADR-014, ADR-017 §7, ADR-019).
class ChefProfileHeader extends StatelessWidget {
  const ChefProfileHeader({
    required this.profile,
    required this.isOwnProfile,
    this.onSettingsTap,
    this.onNewRecipeTap,
    this.onAvatarTap,
    this.isUploadingAvatar = false,
    this.avatarUploadProgress,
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

  /// Callback when tapping the avatar to upload, replace, or remove it.
  ///
  /// When `null`, no edit badge or tap affordance is rendered.
  final VoidCallback? onAvatarTap;

  /// Whether an avatar upload or removal is currently in progress.
  final bool isUploadingAvatar;

  /// Optional upload progress in `[0.0, 1.0]` shown over the avatar.
  final double? avatarUploadProgress;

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
              _buildAvatar(
                context,
                effectiveDisplayName: effectiveDisplayName,
                cs: cs,
                l10nLabel: l10n.profileEditAvatarSemantics,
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

  Widget _buildAvatar(
    BuildContext context, {
    required String effectiveDisplayName,
    required ColorScheme cs,
    required String l10nLabel,
  }) {
    final avatar = GgAvatar(
      name: effectiveDisplayName,
      seed: profile.handle,
      size: 56,
      imageUrl: profile.avatar?.url,
      cacheKey: profile.avatar?.mediaId,
    );

    if (onAvatarTap == null && !isUploadingAvatar) {
      return avatar;
    }

    final avatarWithOverlay = SizedBox(
      width: 56,
      height: 56,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          avatar,
          if (isUploadingAvatar)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: cs.scrim.withValues(alpha: 0.54),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      value: avatarUploadProgress,
                      strokeWidth: 2.5,
                      color: GastroColors.dark.onSurface,
                    ),
                  ),
                ),
              ),
            )
          else
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: cs.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: cs.surface, width: 2),
                ),
                child: Icon(
                  Icons.camera_alt_outlined,
                  size: 12,
                  color: cs.onPrimary,
                ),
              ),
            ),
        ],
      ),
    );

    return Semantics(
      container: true,
      button: true,
      enabled: !isUploadingAvatar,
      label: l10nLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: isUploadingAvatar ? null : onAvatarTap,
          child: ExcludeSemantics(child: avatarWithOverlay),
        ),
      ),
    );
  }
}
