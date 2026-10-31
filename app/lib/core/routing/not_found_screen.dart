import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:gastrogit/core/routing/app_routes.dart';
import 'package:gastrogit/design_system/components/illustrations/gg_illustration.dart';
import 'package:gastrogit/design_system/components/states/gg_empty_state.dart';

/// Branded 404 screen rendering [GgEmptyState] with not_found illustration (ADR-018 §6).
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({
    super.key,
    this.path,
    this.onGoHome,
  });

  final String? path;
  final VoidCallback? onGoHome;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GastroGit'),
      ),
      body: GgEmptyState(
        illustration: GgIllustrationType.notFound,
        title: 'Page not found',
        message: path != null
            ? 'The requested page "$path" could not be found or may have moved.'
            : 'The requested page could not be found.',
        actionLabel: 'Explore recipes',
        onAction: onGoHome ?? () => context.go(AppRoutes.explore),
      ),
    );
  }
}
