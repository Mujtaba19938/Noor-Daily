import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noor_daily/domain/voice.dart';
import 'package:noor_daily/features/settings/setting_rows.dart';
import 'package:noor_daily/features/voice/voice_library.dart';
import 'package:noor_daily/features/voice/voice_screen.dart';
import 'package:noor_daily/l10n/strings.dart';
import 'package:noor_daily/state.dart';
import 'package:noor_daily/theme/app_theme.dart';
import 'package:noor_daily/widgets/common.dart';

/// The recordings of the next ayahs.
final nextClipsProvider = FutureProvider.autoDispose<List<Clip>>((ref) {
  ref
    ..watch(settingsProvider.select((s) => (s.tarjumah, s.tarjumahLanguage, s.tafsirLanguage)))
    ..watch(progressProvider.select((p) => p.ayahs.first));
  return ref.read(voiceLibraryProvider.notifier).nextClips();
});

String clipSize(Strings strings, Iterable<Clip> clips) =>
    megabytes(strings, clips.fold(0, (sum, clip) => sum + clip.bytes));

String megabytes(Strings strings, int bytes) => strings.megabytes('${(bytes / 1000000).ceil()}');

/// Offers the Urdu voice on the home page, until it is answered.
class VoiceCard extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = Strings.of(context);
    final offered = ref.watch(
      settingsProvider.select((s) => s.listensInUrdu && s.keepVoice == null),
    );
    final clips = offered ? ref.watch(nextClipsProvider).value : null;
    if (clips == null) return const SizedBox.shrink();
    final library = ref.read(voiceLibraryProvider.notifier);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(strings.voiceOffer, style: context.text.titleMedium),
            Text(strings.voiceOfferBody(clipSize(strings, clips)), style: context.text.bodySmall),
            const SizedBox(height: 10),
            PillButton(
              icon: Icons.record_voice_over_rounded,
              label: strings.voiceDownload,
              onPressed: () {
                unawaited(library.keepNext(keep: true));
                Navigator.of(context).push(VoiceScreen.route());
              },
            ),
            TextButton(
              onPressed: () => unawaited(library.keepNext(keep: false)),
              style: TextButton.styleFrom(
                foregroundColor: context.colors.textSoft,
                textStyle: context.text.titleSmall,
                minimumSize: const Size(48, 48),
              ),
              child: Text(strings.voiceLater),
            ),
          ],
        ),
      ),
    );
  }
}

/// Leads from the settings to the downloads.
class VoiceRow extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = Strings.of(context);
    final state = ref.watch(voiceLibraryProvider);
    return SettingRow(
      title: strings.voice,
      body: state.queue.isNotEmpty
          ? strings.gettingRecording
          : state.files.isEmpty
          ? strings.voiceNone
          : strings.voiceReady,
      icon: Icons.record_voice_over_outlined,
      trailing: Icon(Icons.chevron_right_rounded, color: context.colors.textSoft),
      onTap: () => Navigator.of(context).push(VoiceScreen.route()),
    );
  }
}
