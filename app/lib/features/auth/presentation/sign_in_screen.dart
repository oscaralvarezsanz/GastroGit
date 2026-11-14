import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/core/routing/app_routes.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/feedback/gg_banner.dart';
import 'package:gastrogit/design_system/components/gg_tone.dart';
import 'package:gastrogit/design_system/components/inputs/gg_text_field.dart';
import 'package:gastrogit/design_system/components/navigation/gg_floating_top_bar.dart';
import 'package:gastrogit/design_system/layout/max_width_box.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';

/// Sign-in screen authenticating chefs using handle and password (ADR-014, ADR-018 §6).
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key, this.from});

  final String? from;

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _handleController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  String? _bannerError;
  GgTone _bannerTone = GgTone.error;
  int _countdownSeconds = 0;
  Timer? _countdownTimer;

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _handleController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _startCountdown(int seconds) {
    _countdownTimer?.cancel();
    setState(() {
      _countdownSeconds = seconds;
    });
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_countdownSeconds <= 1) {
        timer.cancel();
        setState(() {
          _countdownSeconds = 0;
          _bannerError = null;
        });
      } else {
        setState(() {
          _countdownSeconds--;
        });
      }
    });
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final handle = _handleController.text.trim();
    final password = _passwordController.text;

    if (handle.isEmpty || password.isEmpty) {
      setState(() {
        _bannerError = l10n.errorInvalidCredentials;
        _bannerTone = GgTone.error;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _bannerError = null;
    });

    try {
      await ref
          .read(authControllerProvider.notifier)
          .signIn(handle: handle, password: password);

      if (!mounted) return;

      // Successful sign in -> navigate to return target or /explore
      final returnTarget = widget.from;
      if (returnTarget != null &&
          returnTarget.startsWith('/') &&
          !returnTarget.startsWith('//') &&
          returnTarget != AppRoutes.welcome &&
          returnTarget != AppRoutes.signIn &&
          returnTarget != AppRoutes.signUp) {
        context.go(returnTarget);
      } else {
        context.go(AppRoutes.explore);
      }
    } on RateLimitedFailure catch (e) {
      final seconds = e.retryAfter?.inSeconds ?? 10;
      _startCountdown(seconds);
    } on UnauthenticatedFailure {
      setState(() {
        _bannerError = l10n.errorInvalidCredentials;
        _bannerTone = GgTone.error;
      });
    } on NetworkFailure {
      setState(() {
        _bannerError = l10n.errorNetwork;
        _bannerTone = GgTone.warning;
      });
    } on DioException catch (dioErr) {
      final error = dioErr.error;
      if (error is RateLimitedFailure) {
        final seconds = error.retryAfter?.inSeconds ?? 10;
        _startCountdown(seconds);
      } else if (error is UnauthenticatedFailure ||
          dioErr.response?.statusCode == 401) {
        setState(() {
          _bannerError = l10n.errorInvalidCredentials;
          _bannerTone = GgTone.error;
        });
      } else if (error is NetworkFailure) {
        setState(() {
          _bannerError = l10n.errorNetwork;
          _bannerTone = GgTone.warning;
        });
      } else {
        setState(() {
          _bannerError = l10n.errorGeneric;
          _bannerTone = GgTone.error;
        });
      }
    } catch (_) {
      setState(() {
        _bannerError = l10n.errorInvalidCredentials;
        _bannerTone = GgTone.error;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    final isSubmitDisabled = _isLoading || _countdownSeconds > 0;
    final signUpRoute = widget.from != null
        ? AppRoutes.signUpWithFrom(widget.from!)
        : AppRoutes.signUp;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            GgFloatingTopBar(title: Text(l10n.authSignInTitle)),
            // Top Error Banner
            if (_countdownSeconds > 0)
              GgBanner(
                tone: GgTone.warning,
                message: l10n.errorRateLimitedCountdown(_countdownSeconds),
              )
            else if (_bannerError != null)
              GgBanner(
                tone: _bannerTone,
                message: _bannerError!,
                onDismiss: () => setState(() => _bannerError = null),
              ),

            // Form Content
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: GastroSpacing.xlValue,
                    vertical: GastroSpacing.lgValue,
                  ),
                  child: MaxWidthBox(
                    maxWidth: 420,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.authSignInSubtitle,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: GastroSpacing.xxlValue),

                        // Handle Input
                        GgTextField(
                          label: l10n.authHandleLabel,
                          controller: _handleController,
                          hint: l10n.authHandleHint,
                          monospace: true,
                          prefixIcon: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 10),
                            child: Center(
                              widthFactor: 1,
                              heightFactor: 1,
                              child: Text(
                                '@',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                          textInputAction: TextInputAction.next,
                        ),
                        const SizedBox(height: GastroSpacing.lgValue),

                        // Password Input
                        GgTextField(
                          label: l10n.authPasswordLabel,
                          controller: _passwordController,
                          obscure: true,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) {
                            if (!isSubmitDisabled) _submit();
                          },
                        ),
                        const SizedBox(height: GastroSpacing.xxlValue),

                        // Submit Button
                        GgButton(
                          label: l10n.authSignInCTA,
                          variant: GgButtonVariant.primary,
                          expand: true,
                          isLoading: _isLoading,
                          onPressed: isSubmitDisabled ? null : _submit,
                        ),
                        const SizedBox(height: GastroSpacing.xlValue),

                        // Link to Sign Up
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              l10n.authNoAccount,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(width: 4),
                            TextButton(
                              onPressed: () =>
                                  context.pushReplacement(signUpRoute),
                              child: Text(
                                l10n.authSignUpLink,
                                style: TextStyle(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
