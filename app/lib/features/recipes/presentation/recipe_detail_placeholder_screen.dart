import 'package:flutter/material.dart';
import 'package:gastrogit/design_system/domain/branch_pill.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/design_system/domain/recipe_address.dart';
import 'package:gastrogit/design_system/layout/max_width_box.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';

/// Placeholder screen for recipe detail routes (/:owner/:slug and optional tree/:branch).
class RecipeDetailPlaceholderScreen extends StatelessWidget {
  const RecipeDetailPlaceholderScreen({
    super.key,
    required this.owner,
    required this.slug,
    this.branch,
  });

  final String owner;
  final String slug;
  final String? branch;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: RecipeAddress(ownerHandle: owner, slug: slug),
      ),
      body: MaxWidthBox(
        child: Padding(
          padding: const EdgeInsets.all(GastroSpacing.lgValue),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RecipeAddress(ownerHandle: owner, slug: slug),
              if (branch != null) ...[
                const SizedBox(height: GastroSpacing.smValue),
                BranchPill(branch: BranchView(name: branch!)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
