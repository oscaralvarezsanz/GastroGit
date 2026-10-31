import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/features/auth/presentation/sign_up_screen.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(
  name: 'SignUpScreen',
  type: SignUpScreen,
  path: '[Features]/Auth',
)
Widget signUpUseCase(BuildContext context) {
  return const ProviderScope(
    child: SignUpScreen(),
  );
}
