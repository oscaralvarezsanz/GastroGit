import 'package:flutter/material.dart';

void main() {
  runApp(const GastroGitApp());
}

/// Phase 0 placeholder. The real app shell (theme, routing, l10n, API client) is built in Phase 3 once the
/// brand identity and design system are approved (gate G4).
class GastroGitApp extends StatelessWidget {
  const GastroGitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GastroGit',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: const Scaffold(body: Center(child: Text('GastroGit'))),
    );
  }
}
