import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/core/routing/app_routes.dart';
import 'package:gastrogit/design_system/components/overlays/gg_bottom_sheet.dart';
import 'package:gastrogit/design_system/tokens/gastro_breakpoints.dart';
import 'package:gastrogit/features/auth/presentation/widgets/guest_prompt_view.dart';

/// Contextually prompts unauthenticated guests to sign in or create an account (ADR-018 §6).
///
/// Returns `true` if the user completed or initiated authentication, or `false` if cancelled.
Future<bool> showRequireAuthSheet(
  BuildContext context, {
  String? title,
  String? description,
  String? returnUri,
}) async {
  final l10n = context.l10n;
  final effectiveTitle = title ?? l10n.requireAuthTitle;
  final effectivePitch = description ?? l10n.requireAuthPitch;
  final targetUri = returnUri ?? AppRoutes.explore;

  final windowSize = WindowSize.of(context);
  final isCompact = windowSize == WindowSize.compact;

  Widget buildContent(BuildContext ctx) {
    return GuestPromptView(
      redirectUri: targetUri,
      title: effectiveTitle,
      description: effectivePitch,
      onSignIn: () {
        Navigator.of(ctx, rootNavigator: true).pop(true);
        ctx.push(AppRoutes.signInWithFrom(targetUri));
      },
      onSignUp: () {
        Navigator.of(ctx, rootNavigator: true).pop(true);
        ctx.push(AppRoutes.signUpWithFrom(targetUri));
      },
    );
  }

  if (isCompact) {
    final result = await showGgBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SingleChildScrollView(child: buildContent(ctx)),
    );
    return result ?? false;
  } else {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: buildContent(ctx),
        ),
      ),
    );
    return result ?? false;
  }
}
