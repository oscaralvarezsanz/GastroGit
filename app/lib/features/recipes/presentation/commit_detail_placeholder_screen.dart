import 'package:flutter/material.dart';
import 'package:gastrogit/design_system/domain/commit_hash.dart';
import 'package:gastrogit/design_system/domain/recipe_address.dart';
import 'package:gastrogit/design_system/layout/max_width_box.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';

/// Placeholder screen for commit detail deep link (/:owner/:slug/commits/:hash).
class CommitDetailPlaceholderScreen extends StatelessWidget {
  const CommitDetailPlaceholderScreen({
    super.key,
    required this.owner,
    required this.slug,
    required this.hash,
  });

  final String owner;
  final String slug;
  final String hash;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Commit'),
      ),
      body: MaxWidthBox(
        child: Padding(
          padding: const EdgeInsets.all(GastroSpacing.lgValue),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RecipeAddress(ownerHandle: owner, slug: slug),
              const SizedBox(height: GastroSpacing.mdValue),
              CommitHash(hash: hash),
            ],
          ),
        ),
      ),
    );
  }
}
