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
import 'package:gastrogit/features/auth/domain/handle_validator.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';

/// Sign-up screen registering new chef accounts with live handle validation (ADR-014, ADR-018 §6).
class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key, this.from});

  final String? from;

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _handleController = TextEditingController();
  final _displayNameController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  String? _handleError;
  String? _displayNameError;
  String? _passwordError;
  String? _bannerError;
  GgTone _bannerTone = GgTone.error;

  @override
  void dispose() {
    _handleController.dispose();
    _displayNameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onHandleChanged(String value) {
    if (_handleError != null) {
      setState(() {
        _handleError = null;
      });
    }
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final rawHandle = _handleController.text;
    final rawDisplayName = _displayNameController.text;
    final rawPassword = _passwordController.text;

    // Client-side validation
    final handleValidation = HandleValidator.validate(rawHandle);
    final displayNameValidation = HandleValidator.validateDisplayName(
      rawDisplayName,
    );
    final passwordValidation = HandleValidator.validatePassword(rawPassword);

    if (handleValidation != null ||
        displayNameValidation != null ||
        passwordValidation != null) {
      setState(() {
        _handleError = handleValidation;
        _displayNameError = displayNameValidation;
        _passwordError = passwordValidation;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _handleError = null;
      _displayNameError = null;
      _passwordError = null;
      _bannerError = null;
    });

    try {
      await ref
          .read(authControllerProvider.notifier)
          .signUp(
            handle: rawHandle,
            displayName: rawDisplayName.trim().isNotEmpty
                ? rawDisplayName.trim()
                : null,
            password: rawPassword,
          );

      if (!mounted) return;

      // Successful sign up -> navigate to return target or /explore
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
    } on ConflictFailure {
      setState(() {
        _handleError = l10n.errorHandleTaken;
      });
    } on ValidationFailure catch (v) {
      String? findError(String field) =>
          v.fieldErrors.where((f) => f.field == field).firstOrNull?.message;
      setState(() {
        _handleError = findError('handle');
        _displayNameError = findError('displayName');
        _passwordError = findError('password');
        if (_handleError == null &&
            _displayNameError == null &&
            _passwordError == null) {
          _bannerError = v.detail ?? l10n.errorValidation;
          _bannerTone = GgTone.error;
        }
      });
    } on NetworkFailure {
      setState(() {
        _bannerError = l10n.errorNetwork;
        _bannerTone = GgTone.warning;
      });
    } on DioException catch (dioErr) {
      final error = dioErr.error;
      if (error is ConflictFailure || dioErr.response?.statusCode == 409) {
        setState(() {
          _handleError = l10n.errorHandleTaken;
        });
      } else if (error is ValidationFailure) {
        String? findError(String field) => error.fieldErrors
            .where((f) => f.field == field)
            .firstOrNull
            ?.message;
        setState(() {
          _handleError = findError('handle');
          _displayNameError = findError('displayName');
          _passwordError = findError('password');
          if (_handleError == null &&
              _displayNameError == null &&
              _passwordError == null) {
            _bannerError = error.detail ?? l10n.errorValidation;
            _bannerTone = GgTone.error;
          }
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
        _bannerError = l10n.errorGeneric;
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

    final signInRoute = widget.from != null
        ? AppRoutes.signInWithFrom(widget.from!)
        : AppRoutes.signIn;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            GgFloatingTopBar(title: Text(l10n.authSignUpTitle)),
            // Top Error Banner
            if (_bannerError != null)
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
                          l10n.authSignUpSubtitle,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: GastroSpacing.xxlValue),

                        // Handle Input with @ prefix and monospace font
                        GgTextField(
                          label: l10n.authHandleLabel,
                          controller: _handleController,
                          hint: l10n.authHandleHint,
                          helper: l10n.authHandleHelper,
                          errorText: _handleError,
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
                          onChanged: _onHandleChanged,
                        ),
                        const SizedBox(height: GastroSpacing.lgValue),

                        // Display Name Input (optional)
                        GgTextField(
                          label: l10n.authDisplayNameLabel,
                          controller: _displayNameController,
                          hint: l10n.authDisplayNameHint,
                          helper: l10n.authDisplayNameHelper,
                          errorText: _displayNameError,
                          textInputAction: TextInputAction.next,
                        ),
                        const SizedBox(height: GastroSpacing.lgValue),

                        // Password Input
                        GgTextField(
                          label: l10n.authPasswordLabel,
                          controller: _passwordController,
                          helper: l10n.authPasswordHelper,
                          errorText: _passwordError,
                          obscure: true,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) {
                            if (!_isLoading) _submit();
                          },
                        ),
                        const SizedBox(height: GastroSpacing.xxlValue),

                        // Submit Button
                        GgButton(
                          label: l10n.authCreateAccount,
                          variant: GgButtonVariant.primary,
                          expand: true,
                          isLoading: _isLoading,
                          onPressed: _isLoading ? null : _submit,
                        ),
                        const SizedBox(height: GastroSpacing.xlValue),

                        // Link to Sign In
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              l10n.authHaveAccount,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(width: 4),
                            TextButton(
                              onPressed: () =>
                                  context.pushReplacement(signInRoute),
                              child: Text(
                                l10n.authSignInLink,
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
