import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/features/auth/presentation/welcome_screen.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(
  name: 'WelcomeScreen',
  type: WelcomeScreen,
  path: '[Features]/Auth',
)
Widget welcomeUseCase(BuildContext context) {
  return const ProviderScope(
    child: WelcomeScreen(),
  );
}
