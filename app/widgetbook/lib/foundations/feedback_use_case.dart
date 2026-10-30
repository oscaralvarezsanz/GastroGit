import 'package:flutter/material.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/feedback/gg_banner.dart';
import 'package:gastrogit/design_system/components/feedback/gg_snackbar.dart';
import 'package:gastrogit/design_system/components/gg_tone.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(
  name: 'Banner & Snackbar',
  type: GgBanner,
  path: '[Foundations]',
)
Widget feedbackUseCase(BuildContext context) {
  final tone = context.knobs.list(
    label: 'Tone',
    options: GgTone.values,
    initialOption: GgTone.warning,
    labelBuilder: (t) => t.name,
  );

  final message = context.knobs.string(
    label: 'Banner Message',
    initialValue: 'You are offline. Showing cached recipes.',
  );

  return Scaffold(
    body: Column(
      children: [
        GgBanner(
          message: message,
          tone: tone,
          onDismiss: () {},
        ),
        const Spacer(),
        Center(
          child: GgButton(
            label: 'Trigger Snackbar',
            onPressed: () {
              showGgSnackbar(
                context,
                message: 'Action completed with tone: ${tone.name}',
                tone: tone,
                actionLabel: 'Undo',
                onAction: () {},
              );
            },
          ),
        ),
        const Spacer(),
      ],
    ),
  );
}
