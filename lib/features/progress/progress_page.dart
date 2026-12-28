import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';
import 'package:noor_daily/domain/day.dart';
import 'package:noor_daily/domain/progress.dart';
import 'package:noor_daily/features/labels.dart';
import 'package:noor_daily/features/listening/listen_bar.dart';
import 'package:noor_daily/features/reading/item_views.dart';
import 'package:noor_daily/features/reading/reading_screen.dart';
import 'package:noor_daily/l10n/strings.dart';
import 'package:noor_daily/state.dart';
import 'package:noor_daily/theme/app_theme.dart';
import 'package:noor_daily/theme/night_sky.dart';
import 'package:noor_daily/widgets/common.dart';

class ProgressPage extends ConsumerWidget {
  const new({super.key});

  static const _days = 30;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = Strings.of(context);
    final progress = ref.watch(progressProvider);
    final today = Day.of(ref.watch(clockProvider)());
    final number = NumberFormat.decimalPattern('en');
    final month = [for (var ago = _days - 1; ago >= 0; ago--) progress.completedOn(today - ago)];

    return ListView(
      padding: EdgeInsets.fromLTRB(18, 20, 18, 120 + MediaQuery.viewPaddingOf(context).bottom),
      children: [
        Semantics(
          header: true,
          child: Text(
            strings.progress,
            style: context.text.headlineSmall,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 24),
        Center(
          child: MergeSemantics(
            child: SizedBox.square(
              dimension: 220,
              child: CustomPaint(
                painter: _RingPainter(progress.ayahsRead / Progress.ayahTotal, context.colors),
                child: Padding(
                  padding: const EdgeInsets.all(34),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          number.format(progress.ayahsRead),
                          style: appText(strings.language, 40, weight: 700, height: 1.1),
                        ),
                        Text(strings.ayahsReadLabel, style: context.text.titleSmall),
                        Text(
                          strings.ofTotal(number.format(Progress.ayahTotal)),
                          style: context.text.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 28),
        GlassCard(
          child: Row(
            children: [
              const IconDisc(
                child: Icon(Icons.local_fire_department_rounded, color: AppColors.brightGold),
              ),
              const SizedBox(width: 14),
              Expanded(child: Text(strings.currentStreak, style: context.text.titleMedium)),
              Text(strings.days(progress.streakOn(today)), style: context.text.titleLarge),
            ],
          ),
        ),
        const SizedBox(height: 10),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(strings.last30, style: context.text.titleMedium),
              Text(
                strings.daysFinished(month.where((done) => done).length),
                style: context.text.bodySmall,
              ),
              const SizedBox(height: 14),
              ExcludeSemantics(child: _MonthGrid(month)),
            ],
          ),
        ),
        SectionTitle(strings.saved),
        if (progress.saved.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              strings.savedEmpty,
              style: context.text.bodyMedium!.copyWith(color: context.colors.textSoft),
            ),
          ),
        for (final key in progress.saved.reversed) ...[
          _SavedCard(key, key: ValueKey(key)),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _RingPainter extends CustomPainter {
  const new(this.share, this.colors);

  final double share;
  final AppColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(10);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 2 * pi, false, stroke..color = colors.surfaceRaised);
    if (share == 0) return;
    canvas.drawArc(
      rect,
      -pi / 2,
      // Even the first ayah should be visible.
      2 * pi * max(share, 0.004),
      false,
      stroke
        ..shader = LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [colors.accent, AppColors.teal, AppColors.blue],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.share != share || oldDelegate.colors != colors;
}

/// The last 30 days, oldest first, ten to a row. Today is outlined.
class _MonthGrid extends StatelessWidget {
  const new(this.days);

  final List<bool> days;

  @override
  Widget build(BuildContext context) => GridView.count(
    crossAxisCount: 10,
    mainAxisSpacing: 7,
    crossAxisSpacing: 7,
    padding: EdgeInsets.zero,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    children: [
      for (final (index, done) in days.indexed)
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: done ? AppColors.teal : context.colors.surfaceRaised,
            border: index == days.length - 1
                ? Border.all(color: context.colors.gold, width: 1.5)
                : null,
          ),
          child: done
              ? const FittedBox(
                  child: Padding(
                    padding: EdgeInsets.all(5),
                    child: Icon(Icons.check_rounded, color: AppColors.onColour),
                  ),
                )
              : null,
        ),
    ],
  );
}

/// The title and text of a saved item: `q` and a position, or `h` and an index.
({String title, String text, Widget view})? _savedItem(
  BuildContext context,
  WidgetRef ref,
  String key,
) {
  final strings = Strings.of(context);
  final index = int.parse(key.substring(1));
  final language = ref.watch(settingsProvider.select((s) => s.tarjumahLanguage));
  if (key.startsWith('h')) {
    final hadith = ref.watch(hadithsProvider).value?[index];
    if (hadith == null) return null;
    return (
      title: strings.reference(hadith),
      text: hadith.textIn(language),
      view: HadithView(index),
    );
  }
  final placed = ref.watch(ayahProvider(index)).value;
  if (placed == null) return null;
  final tarjumah = ref.watch(settingsProvider.select((s) => s.tarjumah));
  return (
    title: strings.place(placed.ref),
    text: placed.ayah.tarjumahs[(language, tarjumah)]!,
    view: AyahView(index),
  );
}

class _SavedCard extends ConsumerWidget {
  const new(this.savedKey, {super.key});

  final String savedKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = _savedItem(context, ref, savedKey);
    return GlassCard(
      onTap: () =>
          Navigator.of(context)
              .push(MaterialPageRoute<void>(builder: (_) => _SavedItemScreen(savedKey))),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item?.title ?? '', style: context.text.titleMedium),
                SizedBox(
                  width: double.infinity,
                  child: InLanguage(
                    ref.watch(settingsProvider.select((s) => s.tarjumahLanguage)),
                    builder: (context) => Text(
                      item?.text ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodyMedium!.copyWith(color: context.colors.textSoft),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Icon(Icons.bookmark_rounded, color: context.colors.gold),
        ],
      ),
    );
  }
}

class _SavedItemScreen extends ConsumerWidget {
  const new(this.savedKey);

  final String savedKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = _savedItem(context, ref, savedKey);
    return Scaffold(
      body: NightSky(
        child: SafeArea(
          child: Column(
            children: [
              ReadingHeader(title: item?.title ?? '', savedKey: savedKey),
              Expanded(child: item?.view ?? const Loading()),
              if (savedKey.startsWith('q'))
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
                  child: ListenBar(int.parse(savedKey.substring(1))),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
