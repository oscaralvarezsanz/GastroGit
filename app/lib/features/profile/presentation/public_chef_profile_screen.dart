import 'package:flutter/material.dart';

/// Screen displaying a chef's public profile and recipes (ADR-014, ADR-018, ADR-019).
class PublicChefProfileScreen extends StatelessWidget {
  const PublicChefProfileScreen({required this.handle, super.key});

  final String handle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('@$handle')),
      body: Center(child: Text('Chef $handle')),
    );
  }
}
