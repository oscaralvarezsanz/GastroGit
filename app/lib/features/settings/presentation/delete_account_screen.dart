import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/core/routing/app_routes.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/containers/gg_card.dart';
import 'package:gastrogit/design_system/components/feedback/gg_banner.dart';
import 'package:gastrogit/design_system/components/feedback/gg_snackbar.dart';
import 'package:gastrogit/design_system/components/gg_tone.dart';
import 'package:gastrogit/design_system/components/inputs/gg_text_field.dart';
import 'package:gastrogit/design_system/components/navigation/gg_floating_top_bar.dart';
import 'package:gastrogit/design_system/layout/max_width_box.dart';
import 'package:gastrogit/design_system/theme/theme_context_ext.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';

/// Store-compliant account deletion confirmation screen (Apple 5.1.1(v), Google Play, ADR-014 §2.5).
class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() =>
      _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  final _handleInputController = TextEditingController();
  bool _isDeleting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _handleInputController.dispose();
    super.dispose();
  }

  bool _isMatch(String expectedHandle) {
    final typed = _handleInputController.text.trim().toLowerCase();
    final target = expectedHandle.trim().toLowerCase();
    return typed == target || typed == '@$target';
  }

  Future<void> _handleDelete() async {
    final l10n = context.l10n;
    setState(() {
      _isDeleting = true;
      _errorMessage = null;
    });

    try {
      await ref.read(authControllerProvider.notifier).deleteAccount();

      if (!mounted) return;

      context.go(AppRoutes.welcome);
      showGgSnackbar(
        context,
        message: l10n.settingsAccountDeletedSuccess,
        tone: GgTone.info,
      );
    } catch (_) {
      if (mounted) {
        setState(() {
          _errorMessage = l10n.errorGeneric;
          _isDeleting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final authState = ref.watch(authControllerProvider);

    final user = switch (authState) {
      AuthAuthenticated(:final user) => user,
      _ => null,
    };

    if (user == null) {
      return Scaffold(
        body: Column(
          children: [
            GgFloatingTopBar(title: Text(l10n.settingsDeleteAccountTitle)),
            Expanded(
              child: Center(
                child: GgButton(
                  label: l10n.actionSignIn,
                  variant: GgButtonVariant.primary,
                  onPressed: () => context.go(AppRoutes.signIn),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final isMatch = _isMatch(user.handle);
    final isButtonEnabled = isMatch && !_isDeleting;

    return Scaffold(
      body: Column(
        children: [
          GgFloatingTopBar(title: Text(l10n.settingsDeleteAccountTitle)),
          Expanded(
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: GastroSpacing.xlValue,
                  vertical: GastroSpacing.lgValue,
                ),
                child: Center(
                  child: MaxWidthBox(
                    maxWidth: 540,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_errorMessage != null) ...[
                          GgBanner(
                            tone: GgTone.error,
                            message: _errorMessage!,
                            onDismiss: () =>
                                setState(() => _errorMessage = null),
                          ),
                          const SizedBox(height: GastroSpacing.lgValue),
                        ],

                        // Warning Card
                        GgCard(
                          child: Padding(
                            padding: const EdgeInsets.all(
                              GastroSpacing.lgValue,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.warning_amber_rounded,
                                      color: context.colors.error,
                                      size: 28,
                                    ),
                                    const SizedBox(
                                      width: GastroSpacing.smValue,
                                    ),
                                    Expanded(
                                      child: Text(
                                        l10n.settingsDeleteAccountWarning,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: context.colors.error,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: GastroSpacing.mdValue),
                                _ConsequenceItem(
                                  text: l10n.settingsDeleteAccountConsequence1,
                                ),
                                _ConsequenceItem(
                                  text: l10n.settingsDeleteAccountConsequence2,
                                ),
                                _ConsequenceItem(
                                  text: l10n.settingsDeleteAccountConsequence3,
                                ),
                                _ConsequenceItem(
                                  text: l10n.settingsDeleteAccountConsequence4,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: GastroSpacing.xxlValue),

                        // Handle confirmation instruction
                        Text(
                          l10n.settingsDeleteAccountTypeInstruction(
                            user.handle,
                          ),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: GastroSpacing.smValue),

                        // Monospace Input
                        GgTextField(
                          label: l10n.authHandleLabel,
                          controller: _handleInputController,
                          hint: '@${user.handle}',
                          monospace: true,
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: GastroSpacing.xxlValue),

                        // Destructive Delete Button
                        GgButton(
                          label: l10n.settingsDeleteAccountConfirmButton,
                          variant: GgButtonVariant.destructive,
                          isLoading: _isDeleting,
                          expand: true,
                          onPressed: isButtonEnabled ? _handleDelete : null,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConsequenceItem extends StatelessWidget {
  const _ConsequenceItem({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
