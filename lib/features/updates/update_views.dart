import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noor_daily/features/settings/setting_rows.dart';
import 'package:noor_daily/features/updates/update_check.dart';
import 'package:noor_daily/l10n/strings.dart';
import 'package:noor_daily/state.dart';
import 'package:noor_daily/theme/app_theme.dart';
import 'package:noor_daily/widgets/common.dart';

/// Offers a newer version at the top of the home page.
class UpdateCard extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = Strings.of(context);
    final UpdateState(:update, :hidden) = ref.watch(updateCheckProvider);
    if (update == null || hidden) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(strings.updateAvailable(update.version), style: context.text.titleMedium),
            Text(strings.updateBody(update.megabytes), style: context.text.bodySmall),
            const SizedBox(height: 10),
            PillButton(
              icon: Icons.download_rounded,
              label: strings.updateNow,
              onPressed: () => unawaited(ref.read(updatesProvider).open(update)),
            ),
            TextButton(
              onPressed: ref.read(updateCheckProvider.notifier).hide,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textSoft,
                textStyle: context.text.titleSmall,
                minimumSize: const Size(48, 48),
              ),
              child: Text(strings.updateLater),
            ),
          ],
        ),
      ),
    );
  }
}

/// The settings row that checks for a new version, or downloads it.
class UpdateRow extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = Strings.of(context);
    final UpdateState(:status, :update) = ref.watch(updateCheckProvider);
    final installed = ref.watch(installedVersionProvider).value ?? '';
    if (status == UpdateStatus.available) {
      return SettingRow(
        title: strings.updateAvailable(update!.version),
        body: strings.updateTap(update.megabytes),
        icon: Icons.download_rounded,
        trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.gold),
        onTap: () => unawaited(ref.read(updatesProvider).open(update)),
      );
    }
    return Semantics(
      liveRegion: true,
      child: SettingRow(
        title: strings.checkForUpdates,
        body: switch (status) {
          UpdateStatus.checking => strings.checkingForUpdates,
          UpdateStatus.current => strings.upToDate(installed),
          UpdateStatus.failed => strings.updateFailed,
          _ => strings.installedVersion(installed),
        },
        icon: Icons.system_update_rounded,
        trailing: status == UpdateStatus.checking
            ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              )
            : const Icon(Icons.refresh_rounded, color: AppColors.textSoft),
        onTap: () => unawaited(ref.read(updateCheckProvider.notifier).check()),
      ),
    );
  }
}
