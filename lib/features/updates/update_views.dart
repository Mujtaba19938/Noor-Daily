import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noor_daily/features/settings/setting_rows.dart';
import 'package:noor_daily/features/updates/update_check.dart';
import 'package:noor_daily/l10n/strings.dart';
import 'package:noor_daily/services/updates.dart';
import 'package:noor_daily/theme/app_theme.dart';
import 'package:noor_daily/widgets/common.dart';

/// Offers a newer version at the top of the home page.
class UpdateCard extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = Strings.of(context);
    final UpdateState(:status, :update, :percent, :hidden) = ref.watch(updateCheckProvider);
    final updates = ref.read(updateCheckProvider.notifier);
    if (update == null || hidden) return const SizedBox.shrink();
    final downloading = status == UpdateStatus.downloading;
    final (title, body, icon, action, onAction) = switch (status) {
      UpdateStatus.ready => (
        strings.updateReady(update.version),
        strings.updateReadyBody,
        Icons.install_mobile_rounded,
        strings.updateInstall,
        updates.install,
      ),
      UpdateStatus.broken => (
        strings.updateAvailable(update.version),
        strings.updateBroken,
        Icons.download_rounded,
        strings.updateContinue,
        updates.download,
      ),
      _ => (
        strings.updateAvailable(update.version),
        strings.updateBody(update.megabytes),
        Icons.download_rounded,
        strings.updateNow,
        updates.download,
      ),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(
                downloading ? strings.updateDownloading(update.version) : title,
                style: context.text.titleMedium,
              ),
            ),
            Text(
              downloading ? strings.updatePercent(percent, update.megabytes) : body,
              style: context.text.bodySmall,
            ),
            const SizedBox(height: 10),
            if (downloading)
              _Bar(percent)
            else
              PillButton(icon: icon, label: action, onPressed: () => unawaited(onAction())),
            TextButton(
              onPressed: downloading ? updates.stop : updates.hide,
              style: TextButton.styleFrom(
                foregroundColor: context.colors.textSoft,
                textStyle: context.text.titleSmall,
                minimumSize: const Size(48, 48),
              ),
              child: Text(downloading ? strings.updateStop : strings.updateLater),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const new(this.percent);

  final int percent;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LinearProgressIndicator(
      value: percent / 100,
      minHeight: 8,
      borderRadius: BorderRadius.circular(4),
      color: context.colors.accent,
      backgroundColor: context.colors.outline,
    ),
  );
}

/// The settings row that checks for a new version, or downloads it.
class UpdateRow extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = Strings.of(context);
    final UpdateState(:status, :update, :percent) = ref.watch(updateCheckProvider);
    final updates = ref.read(updateCheckProvider.notifier);
    final installed = ref.watch(installedVersionProvider).value ?? '';
    if (status == UpdateStatus.downloading) {
      return Column(
        children: [
          SettingRow(
            title: strings.updateDownloading(update!.version),
            body: strings.updatePercent(percent, update.megabytes),
            icon: Icons.downloading_rounded,
            trailing: IconButton(
              onPressed: updates.stop,
              tooltip: strings.updateStop,
              icon: Icon(Icons.close_rounded, color: context.colors.textSoft),
            ),
          ),
          Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 14), child: _Bar(percent)),
        ],
      );
    }
    if (status case UpdateStatus.available || UpdateStatus.broken || UpdateStatus.ready) {
      final ready = status == UpdateStatus.ready;
      return SettingRow(
        title: ready
            ? strings.updateReady(update!.version)
            : strings.updateAvailable(update!.version),
        body: switch (status) {
          UpdateStatus.ready => strings.updateReadyBody,
          UpdateStatus.broken => strings.updateBroken,
          _ => strings.updateTap(update.megabytes),
        },
        icon: ready ? Icons.install_mobile_rounded : Icons.download_rounded,
        trailing: Icon(Icons.chevron_right_rounded, color: context.colors.gold),
        onTap: () => unawaited(ready ? updates.install() : updates.download()),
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
            : Icon(Icons.refresh_rounded, color: context.colors.textSoft),
        onTap: () => unawaited(ref.read(updateCheckProvider.notifier).check()),
      ),
    );
  }
}
