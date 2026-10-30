import 'package:flutter/material.dart';
import 'package:gastrogit/design_system/components/illustrations/gg_illustration.dart';
import 'package:gastrogit/design_system/components/states/gg_empty_state.dart';
import 'package:gastrogit/design_system/components/states/gg_error_state.dart';
import 'package:gastrogit/design_system/components/states/gg_loading_indicator.dart';
import 'package:gastrogit/design_system/components/states/gg_skeleton.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(
  name: 'Empty State',
  type: GgEmptyState,
  path: '[States]',
)
Widget emptyStateUseCase(BuildContext context) {
  final illustration = context.knobs.list(
    label: 'Illustration',
    options: GgIllustrationType.values,
    initialOption: GgIllustrationType.emptyRecipes,
    labelBuilder: (i) => i.name,
  );

  final title = context.knobs.string(
    label: 'Title',
    initialValue: 'No Recipes Yet',
  );

  final message = context.knobs.string(
    label: 'Message',
    initialValue: 'Create your first recipe to start building your culinary library.',
  );

  final actionLabel = context.knobs.string(
    label: 'Action Label',
    initialValue: 'Create Recipe',
  );

  return Scaffold(
    body: Center(
      child: GgEmptyState(
        illustration: illustration,
        title: title,
        message: message,
        actionLabel: actionLabel.isEmpty ? null : actionLabel,
        onAction: () {},
      ),
    ),
  );
}

@widgetbook.UseCase(
  name: 'Error State',
  type: GgErrorState,
  path: '[States]',
)
Widget errorStateUseCase(BuildContext context) {
  final compact = context.knobs.boolean(
    label: 'Compact Variant',
    initialValue: false,
  );

  final title = context.knobs.string(
    label: 'Title',
    initialValue: 'Unable to Load Recipes',
  );

  final message = context.knobs.string(
    label: 'Message',
    initialValue: 'Failed to connect to the server. Check your connection and try again.',
  );

  final withRetry = context.knobs.boolean(
    label: 'Show Retry',
    initialValue: true,
  );

  final withBack = context.knobs.boolean(
    label: 'Show Back (Full only)',
    initialValue: true,
  );

  return Scaffold(
    body: Center(
      child: compact
          ? Padding(
              padding: const EdgeInsets.all(16),
              child: GgErrorState.compact(
                message: message,
                onRetry: withRetry ? () {} : null,
              ),
            )
          : GgErrorState(
              title: title,
              message: message,
              onRetry: withRetry ? () {} : null,
              onBack: withBack ? () {} : null,
            ),
    ),
  );
}

@widgetbook.UseCase(
  name: 'Skeletons',
  type: GgSkeleton,
  path: '[States]',
)
Widget skeletonUseCase(BuildContext context) {
  final skeletonType = context.knobs.list(
    label: 'Skeleton Variant',
    options: const ['Card/List', 'Box', 'Line', 'Circle'],
    initialOption: 'Card/List',
  );

  final disableAnimations = context.knobs.boolean(
    label: 'Simulate Reduced Motion',
    initialValue: false,
  );

  Widget content;
  switch (skeletonType) {
    case 'Box':
      content = const GgSkeleton.box(width: 200, height: 120);
      break;
    case 'Line':
      content = const GgSkeleton.line(width: 180, height: 16);
      break;
    case 'Circle':
      content = const GgSkeleton.circle(size: 64);
      break;
    case 'Card/List':
    default:
      content = SizedBox(
        width: 320,
        child: GgSkeletonList(
          count: 3,
          itemBuilder: (context, index) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              children: const [
                GgSkeleton.circle(size: 40),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GgSkeleton.line(width: 120, height: 14),
                      SizedBox(height: 6),
                      GgSkeleton.line(width: 80, height: 10),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      break;
  }

  return Scaffold(
    body: Center(
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: disableAnimations),
        child: content,
      ),
    ),
  );
}

@widgetbook.UseCase(
  name: 'Loading Indicator',
  type: GgLoadingIndicator,
  path: '[States]',
)
Widget loadingIndicatorUseCase(BuildContext context) {
  final label = context.knobs.string(
    label: 'Label',
    initialValue: 'Loading recipes...',
  );

  return Scaffold(
    body: Center(
      child: GgLoadingIndicator(
        label: label.isEmpty ? null : label,
      ),
    ),
  );
}
