import 'package:flutter/material.dart';
import 'package:gastrogit/design_system/layout/adaptive_scaffold.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(
  name: 'AdaptiveScaffold',
  type: AdaptiveScaffold,
  path: '[Layout]',
)
Widget adaptiveScaffoldUseCase(BuildContext context) {
  final currentIndex = context.knobs.int.slider(
    label: 'Tab Index',
    initialValue: 0,
    min: 0,
    max: 2,
  );

  return AdaptiveScaffold(
    currentIndex: currentIndex,
    onDestinationSelected: (_) {},
    destinations: const [
      AdaptiveScaffoldDestination(
        label: 'Explore',
        icon: Icon(Icons.explore_outlined),
        selectedIcon: Icon(Icons.explore),
      ),
      AdaptiveScaffoldDestination(
        label: 'My Recipes',
        icon: Icon(Icons.menu_book_outlined),
        selectedIcon: Icon(Icons.menu_book),
      ),
      AdaptiveScaffoldDestination(
        label: 'Profile',
        icon: Icon(Icons.person_outline),
        selectedIcon: Icon(Icons.person),
      ),
    ],
    body: Center(
      child: Text(
        'Selected Tab: $currentIndex',
        style: Theme.of(context).textTheme.headlineMedium,
      ),
    ),
  );
}
