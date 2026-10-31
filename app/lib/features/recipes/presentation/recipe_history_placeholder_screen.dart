import 'package:flutter/material.dart';
import 'package:gastrogit/design_system/domain/branch_pill.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/design_system/domain/recipe_address.dart';
import 'package:gastrogit/design_system/layout/max_width_box.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';

/// Placeholder screen for recipe commit history (/::owner/:slug/history).
class RecipeHistoryPlaceholderScreen extends StatelessWidget {
  const RecipeHistoryPlaceholderScreen({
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
        title: const Text('History'),
      ),
      body: MaxWidthBox(
        child: Padding(
          padding: const EdgeInsets.all(GastroSpacing.lgValue),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RecipeAddress(ownerHandle: owner, slug: slug),
              const SizedBox(height: GastroSpacing.smValue),
              if (branch != null) BranchPill(branch: BranchView(name: branch!)),
              const SizedBox(height: GastroSpacing.mdValue),
              const Text('Commit history graph placeholder'),
            ],
          ),
        ),
      ),
    );
  }
}
