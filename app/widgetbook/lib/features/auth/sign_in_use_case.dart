import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/features/auth/presentation/sign_in_screen.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(
  name: 'SignInScreen',
  type: SignInScreen,
  path: '[Features]/Auth',
)
Widget signInUseCase(BuildContext context) {
  return const ProviderScope(
    child: SignInScreen(),
  );
}
