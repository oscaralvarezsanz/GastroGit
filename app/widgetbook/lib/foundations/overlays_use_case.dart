import 'package:flutter/material.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/overlays/gg_bottom_sheet.dart';
import 'package:gastrogit/design_system/components/overlays/gg_dialog.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(
  name: 'Dialog & BottomSheet',
  type: Dialog,
  path: '[Foundations]',
)
Widget overlaysUseCase(BuildContext context) {
  final destructive = context.knobs.boolean(
    label: 'Destructive Dialog',
    initialValue: false,
  );

  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GgButton(
          label: 'Show Modal Dialog',
          onPressed: () {
            showGgDialog(
              context: context,
              title: destructive ? 'Delete Recipe?' : 'Create Branch',
              content: Text(
                destructive
                    ? 'This will permanently delete "Grandma\'s Apple Pie" and all commits.'
                    : 'Branch will be created from origin/main.',
              ),
              destructive: destructive,
              primaryAction: GgButton(
                label: destructive ? 'Delete' : 'Create',
                variant: destructive
                    ? GgButtonVariant.destructive
                    : GgButtonVariant.primary,
                onPressed: () => Navigator.of(context).pop(),
              ),
              secondaryAction: GgButton(
                label: 'Cancel',
                variant: GgButtonVariant.ghost,
                onPressed: () => Navigator.of(context).pop(),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        GgButton(
          label: 'Show Bottom Sheet',
          variant: GgButtonVariant.secondary,
          onPressed: () {
            showGgBottomSheet(
              context: context,
              title: 'Sort & Filter Options',
              builder: (ctx) => Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    ListTile(
                      leading: Icon(Icons.sort_by_alpha_rounded),
                      title: Text('Alphabetical (A-Z)'),
                    ),
                    ListTile(
                      leading: Icon(Icons.access_time_rounded),
                      title: Text('Recently Modified'),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    ),
  );
}
