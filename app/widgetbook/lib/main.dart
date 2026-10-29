import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'addons.dart';
import 'main.directories.g.dart';

void main() {
  runApp(const GastroWidgetbookApp());
}

@widgetbook.App()
class GastroWidgetbookApp extends StatelessWidget {
  const GastroWidgetbookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Widgetbook.material(
      directories: directories,
      addons: widgetbookAddons,
    );
  }
}
