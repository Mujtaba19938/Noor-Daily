import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noor_daily/features/listening/listening.dart';
import 'package:noor_daily/features/settings/setting_rows.dart';
import 'package:noor_daily/l10n/strings.dart';
import 'package:noor_daily/state.dart';
import 'package:noor_daily/theme/app_theme.dart';
import 'package:noor_daily/widgets/common.dart';

/// Plays the ayah at [position], beside the page's main button if it has one.
class ListenBar extends ConsumerWidget {
  const new(this.position, {this.action, super.key});

  final int position;
  final Widget? action;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = Strings.of(context);
    final now = switch (ref.watch(listeningProvider)) {
      final now? when now.position == position => now,
      _ => null,
    };
    final playing = now?.playing ?? false;
    final icon = playing ? Icons.pause_rounded : Icons.play_arrow_rounded;
    final label = playing
        ? strings.pause
        : now == null
        ? strings.listen
        : strings.continueListening;
    void toggle() => ref.read(listeningProvider.notifier).toggle(position);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (now != null) ...[_Status(now), const SizedBox(height: 8)],
        if (action == null)
          PillButton(icon: icon, label: label, onPressed: toggle)
        else
          Row(
            children: [
              IconButton(
                onPressed: toggle,
                tooltip: label,
                icon: Icon(icon, size: 30),
                style: IconButton.styleFrom(
                  fixedSize: const Size.square(54),
                  foregroundColor: context.colors.page,
                  backgroundColor: context.colors.accent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(child: action!),
            ],
          ),
      ],
    );
  }
}

/// What is playing, with a way past it; or why it stopped.
class _Status extends ConsumerWidget {
  const new(this.now);

  final Listening now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = Strings.of(context);
    final part = switch (now.part) {
      ListenPart.ayah => strings.recitation,
      ListenPart.tarjumah => strings.tarjumah,
      ListenPart.tafsir => strings.tafsir,
    };
    final (icon, text) = switch (now.problem) {
      NoVoice(:final language) => (
        Icons.voice_over_off_rounded,
        strings.noVoice(languageNames[language]!),
      ),
      NotDownloaded() => (Icons.cloud_off_rounded, strings.notDownloaded),
      NoSound() => (Icons.error_outline_rounded, strings.noSound),
      null when now.loading => (Icons.downloading_rounded, strings.gettingRecording),
      null => (now.playing ? Icons.graphic_eq_rounded : Icons.pause_rounded, part),
    };
    final message = Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: now.problem == null ? context.colors.accent : context.colors.gold,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Text(
              text,
              style: now.problem == null ? context.text.titleSmall : context.text.bodyMedium,
            ),
          ),
        ),
        if (now.problem == null)
          _textButton(context, strings.skipPart, ref.read(listeningProvider.notifier).skip),
      ],
    );
    return GlassCard(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 6, 4),
      child: now.problem == null
          ? message
          : ConstrainedBox(
              // With very large text it scrolls, and leaves room for the ayah.
              constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.3),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.only(top: 8, end: 10, bottom: 4),
                      child: message,
                    ),
                    if (now.problem is NoVoice)
                      _textButton(
                        context,
                        strings.voiceSettings,
                        () => unawaited(ref.read(narratorProvider).openVoiceSettings()),
                      ),
                  ],
                ),
              ),
            ),
    );
  }

  static Widget _textButton(BuildContext context, String label, VoidCallback onPressed) =>
      TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: context.colors.accent,
          textStyle: context.text.titleSmall,
          minimumSize: const Size(48, 48),
        ),
        child: Text(label),
      );
}
