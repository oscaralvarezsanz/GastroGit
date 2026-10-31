import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/design_system/components/illustrations/gg_illustration.dart';
import 'package:gastrogit/design_system/components/states/gg_empty_state.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/auth/presentation/widgets/guest_prompt_view.dart';

/// Shell placeholder screen for My Recipes tab.
///
/// Displays [GuestPromptView] when viewed as a guest, and an empty recipe state when authenticated.
class MyRecipesPlaceholderScreen extends ConsumerWidget {
  const MyRecipesPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);

    if (authState.isGuest) {
      return const GuestPromptView(
        redirectUri: '/me/recipes',
        title: 'Sign in to access your recipes',
        description:
            'Track version histories, branches, and experimental tweaks for your dishes.',
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('My Recipes')),
      body: const GgEmptyState(
        illustration: GgIllustrationType.emptyRecipes,
        title: 'No recipes yet',
        message:
            'Create your first recipe or fork an existing dish from the Explore feed.',
      ),
    );
  }
}
