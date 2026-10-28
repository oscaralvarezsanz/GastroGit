import 'package:flutter/material.dart';
import 'package:gastrogit/design_system/design_system.dart';

void main() {
  runApp(const GastroGitApp());
}

/// App entrypoint configured with GastroGit light and dark design system themes.
class GastroGitApp extends StatelessWidget {
  const GastroGitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GastroGit',
      debugShowCheckedModeBanner: false,
      theme: GastroTheme.light(),
      darkTheme: GastroTheme.dark(),
      themeMode: ThemeMode.system,
      home: const Scaffold(body: Center(child: Text('GastroGit'))),
    );
  }
}
