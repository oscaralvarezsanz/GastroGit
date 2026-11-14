import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/errors/failure_view.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/containers/gg_card.dart';
import 'package:gastrogit/design_system/components/feedback/gg_snackbar.dart';
import 'package:gastrogit/design_system/components/gg_tone.dart';
import 'package:gastrogit/design_system/components/illustrations/gg_illustration.dart';
import 'package:gastrogit/design_system/components/navigation/gg_floating_top_bar.dart';
import 'package:gastrogit/design_system/components/states/gg_empty_state.dart';
import 'package:gastrogit/design_system/components/states/gg_error_state.dart';
import 'package:gastrogit/design_system/components/states/gg_loading_indicator.dart';
import 'package:gastrogit/design_system/domain/chef_chip.dart';
import 'package:gastrogit/design_system/layout/max_width_box.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';
import 'package:gastrogit/features/moderation/presentation/blocked_chefs_controller.dart';

/// Screen for viewing and unblocking chefs previously blocked by the user.
class BlockedChefsScreen extends ConsumerWidget {
  const BlockedChefsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final asyncBlocked = ref.watch(blockedChefsControllerProvider);

    return Scaffold(
      body: Column(
        children: [
          GgFloatingTopBar(title: Text(l10n.blockedChefsTitle)),
          Expanded(
            child: SafeArea(
              top: false,
              child: asyncBlocked.when(
                loading: () => const Center(child: GgLoadingIndicator()),
                error: (err, _) {
                  if (err is AppFailure) {
                    return err.toErrorState(
                      context: context,
                      onRetry: () => ref
                          .read(blockedChefsControllerProvider.notifier)
                          .refresh(),
                    );
                  }
                  return GgErrorState(
                    title: l10n.errorGeneric,
                    message: err.toString(),
                    onRetry: () => ref
                        .read(blockedChefsControllerProvider.notifier)
                        .refresh(),
                  );
                },
                data: (chefs) {
                  if (chefs.isEmpty) {
                    return Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(GastroSpacing.lgValue),
                        child: GgEmptyState(
                          illustration: GgIllustrationType.emptyRecipes,
                          title: l10n.blockedChefsEmptyTitle,
                          message: l10n.blockedChefsEmptyMessage,
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: GastroSpacing.lgValue,
                      vertical: GastroSpacing.mdValue,
                    ),
                    itemCount: chefs.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: GastroSpacing.smValue),
                    itemBuilder: (context, index) {
                      final chef = chefs[index];
                      return Center(
                        child: MaxWidthBox(
                          maxWidth: 640,
                          child: GgCard(
                            child: Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: GastroSpacing.mdValue,
                              runSpacing: GastroSpacing.smValue,
                              children: [
                                ChefChip(
                                  handle: chef.handle,
                                  displayName: chef.displayName,
                                ),
                                GgButton(
                                  label: l10n.actionUnblock,
                                  variant: GgButtonVariant.secondary,
                                  onPressed: () async {
                                    final ok = await ref
                                        .read(
                                          blockedChefsControllerProvider
                                              .notifier,
                                        )
                                        .unblockChef(chef.handle);
                                    if (ok && context.mounted) {
                                      showGgSnackbar(
                                        context,
                                        message: l10n.unblockChefSuccess(
                                          chef.handle,
                                        ),
                                        tone: GgTone.success,
                                      );
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
