import 'package:flutter/material.dart';
import 'package:gastrogit/design_system/components/containers/gg_avatar.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(
  name: 'Avatar',
  type: GgAvatar,
  path: '[Foundations]',
)
Widget avatarUseCase(BuildContext context) {
  final name = context.knobs.string(
    label: 'Name',
    initialValue: 'Oscar Álvarez',
  );

  final seed = context.knobs.string(
    label: 'Seed (handle)',
    initialValue: 'oscar',
  );

  final size = context.knobs.list(
    label: 'Size',
    options: const [32.0, 40.0, 56.0],
    initialOption: 40.0,
    labelBuilder: (s) => '${s.toInt()} dp',
  );

  return Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: GgAvatar(
        name: name,
        seed: seed,
        size: size,
      ),
    ),
  );
}
