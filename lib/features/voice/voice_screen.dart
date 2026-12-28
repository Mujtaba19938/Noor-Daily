import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noor_daily/data/models.dart';
import 'package:noor_daily/domain/voice.dart';
import 'package:noor_daily/features/labels.dart';
import 'package:noor_daily/features/settings/place_picker.dart';
import 'package:noor_daily/features/settings/setting_rows.dart';
import 'package:noor_daily/features/voice/voice_library.dart';
import 'package:noor_daily/features/voice/voice_views.dart';
import 'package:noor_daily/l10n/strings.dart';
import 'package:noor_daily/state.dart';
import 'package:noor_daily/theme/app_theme.dart';
import 'package:noor_daily/theme/night_sky.dart';
import 'package:noor_daily/widgets/common.dart';

/// Downloads and deletes the Urdu recordings.
class VoiceScreen extends ConsumerWidget {
  const new({super.key});

  static Route<void> route() => MaterialPageRoute(builder: (_) => const VoiceScreen());

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = Strings.of(context);
    final used = ref.watch(settingsProvider.select((s) => s.listensInUrdu));
    final surahs = ref.watch(surahsProvider).value?.surahs;
    final clips = ref.watch(surahClipsProvider);
    final (empty, failed) = ref.watch(
      voiceLibraryProvider.select((s) => (s.files.isEmpty, s.failed)),
    );
    return Scaffold(
      body: NightSky(
        child: SafeArea(
          child: Column(
            children: [
              PageHeader(strings.voice),
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
                      sliver: SliverList.list(
                        children: [
                          Text(strings.voiceBody, style: context.text.bodyMedium),
                          const SizedBox(height: 14),
                          if (failed) ...[_Notice(strings.voiceFailed), const SizedBox(height: 10)],
                          if (used) const _NextAyahs() else _Notice(strings.voiceUnused),
                          if (!empty) ...[
                            const SizedBox(height: 10),
                            GlassCard(
                              padding: EdgeInsets.zero,
                              child: SettingRow(
                                title: strings.voiceDeleteAll,
                                icon: Icons.delete_outline_rounded,
                                onTap: () => unawaited(
                                  _askToDelete(
                                    context,
                                    strings.voiceDeleteAllAsk,
                                    ref.read(voiceLibraryProvider.notifier).removeAll,
                                  ),
                                ),
                              ),
                            ),
                          ],
                          if (used) ...[
                            SectionTitle(strings.voiceSurahs),
                            Text(strings.voiceSurahsBody, style: context.text.bodySmall),
                            const SizedBox(height: 10),
                          ],
                        ],
                      ),
                    ),
                    if (used)
                      switch (clips) {
                        AsyncValue(:final value?) when surahs != null => SliverPadding(
                          padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
                          sliver: SliverList.separated(
                            itemCount: surahs.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 8),
                            itemBuilder: (_, i) => _SurahRow(surahs[i], value[i]),
                          ),
                        ),
                        AsyncValue(hasError: true) => SliverToBoxAdapter(
                          child: LoadError(onRetry: () => ref.invalidate(urduVoiceProvider)),
                        ),
                        _ => const SliverToBoxAdapter(child: Loading()),
                      },
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _askToDelete(
  BuildContext context,
  String question,
  Future<void> Function() delete,
) async {
  final strings = Strings.of(context);
  final yes = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: context.colors.surfaceRaised,
      content: Text(question, style: context.text.bodyLarge),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(strings.cancel)),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(strings.voiceDelete),
        ),
      ],
    ),
  );
  if (yes ?? false) await delete();
}

class _Notice extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => GlassCard(
    child: Row(
      children: [
        Icon(Icons.info_outline_rounded, color: context.colors.gold),
        const SizedBox(width: 12),
        Expanded(
          child: Semantics(liveRegion: true, child: Text(text, style: context.text.bodyMedium)),
        ),
      ],
    ),
  );
}

/// How a download stands: its size, its progress, or that it is there.
String _status(Strings strings, VoiceState state, int what, List<Clip> clips) {
  if (state.queue.firstOrNull == what && state.total > 0) {
    final done = state.done.clamp(0, state.total);
    return strings.voiceProgress('${(done / 1000000).floor()}', megabytes(strings, state.total));
  }
  if (state.queue.contains(what)) return strings.voiceWaiting;
  final size = clipSize(strings, clips);
  return state.has(clips) ? '${strings.voiceReady} · $size' : size;
}

class _Progress extends StatelessWidget {
  const new(this.state);

  final VoiceState state;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
    child: LinearProgressIndicator(
      value: state.total == 0 ? null : (state.done / state.total).clamp(0, 1),
      minHeight: 5,
      borderRadius: BorderRadius.circular(3),
      color: context.colors.accent,
      backgroundColor: context.colors.outline,
    ),
  );
}

class _NextAyahs extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = Strings.of(context);
    final state = ref.watch(voiceLibraryProvider);
    final keep = ref.watch(settingsProvider.select((s) => s.keepVoice ?? false));
    final clips = ref.watch(nextClipsProvider).value ?? const [];
    final library = ref.read(voiceLibraryProvider.notifier);
    final missing = keep && !state.has(clips) && !state.queue.contains(VoiceLibrary.next);
    return GlassCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          SwitchRow(
            title: strings.voiceNext,
            body:
                '${strings.voiceNextBody}\n'
                '${_status(strings, state, VoiceLibrary.next, clips)}',
            icon: Icons.download_for_offline_outlined,
            value: keep,
            onChanged: (keep) => unawaited(library.keepNext(keep: keep)),
          ),
          if (state.queue.firstOrNull == VoiceLibrary.next) _Progress(state),
          if (missing)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: () => unawaited(library.download(VoiceLibrary.next)),
                child: Text(strings.retry),
              ),
            ),
        ],
      ),
    );
  }
}

class _SurahRow extends ConsumerWidget {
  const new(this.surah, this.clips);

  final Surah surah;
  final List<Clip> clips;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = Strings.of(context);
    final state = ref.watch(voiceLibraryProvider);
    final library = ref.read(voiceLibraryProvider.notifier);
    final name = surah.nameIn(strings.language);
    final (icon, label, act) = state.queue.contains(surah.id)
        ? (Icons.close_rounded, strings.cancel, () => library.cancel(surah.id))
        : state.has(clips)
        ? (
            Icons.delete_outline_rounded,
            strings.voiceDelete,
            () => unawaited(
              _askToDelete(context, strings.voiceDeleteAsk(name), () => library.remove(surah.id)),
            ),
          )
        : (Icons.download_rounded, strings.download, () => unawaited(library.download(surah.id)));
    return GlassCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 6, 10),
            child: Row(
              children: [
                IconDisc(filled: false, child: PlainNumber(surah.id)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: context.text.titleMedium),
                      Text(_status(strings, state, surah.id, clips), style: context.text.bodySmall),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: act,
                  tooltip: '$label: $name',
                  icon: Icon(icon, color: context.colors.accent),
                ),
              ],
            ),
          ),
          if (state.queue.firstOrNull == surah.id) _Progress(state),
        ],
      ),
    );
  }
}
