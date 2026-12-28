import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';
import 'package:noor_daily/domain/day.dart';
import 'package:noor_daily/domain/progress.dart';
import 'package:noor_daily/features/labels.dart';
import 'package:noor_daily/features/reading/reading_screen.dart';
import 'package:noor_daily/features/theme_reveal.dart';
import 'package:noor_daily/features/updates/update_views.dart';
import 'package:noor_daily/features/voice/voice_views.dart';
import 'package:noor_daily/l10n/strings.dart';
import 'package:noor_daily/services/reminder_text.dart';
import 'package:noor_daily/state.dart';
import 'package:noor_daily/theme/app_theme.dart';
import 'package:noor_daily/theme/night_sky.dart';
import 'package:noor_daily/widgets/common.dart';

class HomePage extends ConsumerWidget {
  const new({required this.onOpenReminders, super.key});

  final VoidCallback onOpenReminders;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = Strings.of(context);
    final progress = ref.watch(progressProvider);
    final now = ref.watch(clockProvider)();
    return ListView(
      padding: EdgeInsets.fromLTRB(18, 12, 18, 120 + MediaQuery.viewPaddingOf(context).bottom),
      children: [
        Row(
          children: [
            const IconDisc(
              size: 48,
              child: CustomPaint(size: Size.square(22), painter: _MoonPainter()),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(strings.salam, style: context.text.titleLarge),
                  Text(
                    DateFormat.MMMMEEEEd(strings.localeName).format(now),
                    style: context.text.bodySmall,
                  ),
                ],
              ),
            ),
            const _ModeButton(),
            const SizedBox(width: 8),
            RoundButton(
              icon: Icons.notifications_none_rounded,
              label: strings.reminders,
              onPressed: onOpenReminders,
            ),
          ],
        ),
        const SizedBox(height: 20),
        const UpdateCard(),
        const VoiceCard(),
        _GoalCard(progress: progress, streak: progress.streakOn(Day.of(now))),
        SectionTitle(strings.todaysAyahs),
        for (final (item, position) in progress.ayahs.indexed) ...[
          if (item > 0) const SizedBox(height: 10),
          _AyahCard(item: item, position: position, read: progress.isRead(item)),
        ],
        SectionTitle(strings.todaysHadith),
        _HadithCard(index: progress.hadith, read: progress.isRead(Progress.hadithItem)),
      ],
    );
  }
}

/// A sun in the dark mode and a moon in the light one.
class _ModeButton extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = Strings.of(context);
    final dark = ref.watch(settingsProvider.select((s) => s.dark));
    return RoundButton(
      icon: dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
      label: dark ? strings.lightMode : strings.darkMode,
      onPressed: () => changeMode(context, ref, dark: !dark, button: context),
    );
  }
}

class _MoonPainter extends CustomPainter {
  const new();

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    crescent(size.center(Offset.zero), size.width / 2),
    Paint()..color = AppColors.onColour,
  );

  @override
  bool shouldRepaint(_MoonPainter oldDelegate) => false;
}

class _GoalCard extends StatelessWidget {
  const new({required this.progress, required this.streak});

  final Progress progress;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    return OnColour(language: strings.language, builder: (context) => _build(context, strings));
  }

  Widget _build(BuildContext context, Strings strings) {
    const total = Progress.itemsPerDay;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
        gradient: const LinearGradient(
          end: Alignment.bottomRight,
          colors: [Color(0xFF268473), Color(0xFF2A7F82), Color(0xFF2F6E8E)],
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: CustomPaint(
        painter: const _CardPatternPainter(),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.night.withValues(alpha: 0.35),
                    ),
                    child: Icon(Icons.track_changes_rounded, color: context.colors.text),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(strings.todaysGoal, style: context.text.titleLarge),
                        Text(strings.goalBody, style: context.text.bodyMedium),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              ExcludeSemantics(
                child: SizedBox(
                  height: 40,
                  child: CustomPaint(
                    painter: _GoalBarPainter(
                      progress.readCount / total,
                      Directionality.of(context),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _Stat(
                      label: strings.readLabel,
                      value: strings.readOf(progress.readCount, total),
                    ),
                  ),
                  _Stat(
                    label: strings.streakLabel,
                    value: strings.days(streak),
                    icon: Icons.local_fire_department_rounded,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              PillButton(
                translucent: true,
                icon: Icons.menu_book_rounded,
                label: progress.isComplete
                    ? strings.readAgain
                    : progress.readCount == 0
                    ? strings.startReading
                    : strings.continueReading,
                onPressed: () => Navigator.of(context).push(ReadingScreen.route()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const new({required this.label, required this.value, this.icon});

  final String label;
  final String value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      crossAxisAlignment: icon == null ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      children: [
        Text(label, style: context.text.bodySmall!.copyWith(color: context.colors.text)),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 19, color: context.colors.gold),
              const SizedBox(width: 4),
            ],
            Text(value, style: context.text.titleMedium),
          ],
        ),
      ],
    ),
  );
}

class _CardPatternPainter extends CustomPainter {
  const new();

  @override
  void paint(Canvas canvas, Size size) =>
      paintGirih(canvas, Offset.zero & size, cell: 48, opacity: 0.2, color: AppColors.dark.accent);

  @override
  bool shouldRepaint(_CardPatternPainter oldDelegate) => false;
}

/// The filled part of the goal, then hatching for what is left.
class _GoalBarPainter extends CustomPainter {
  const new(this.share, this.direction);

  final double share;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    if (direction == TextDirection.rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final bar = Rect.fromLTRB(0, 4, size.width, size.height - 4);
    final shape = RRect.fromRectAndRadius(bar, Radius.circular(bar.height / 2));
    final line = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..strokeWidth = 1;
    canvas
      ..save()
      ..clipRRect(shape);
    for (var x = -bar.height; x < bar.width; x += 6) {
      canvas.drawLine(Offset(x, bar.bottom), Offset(x + bar.height, bar.top), line);
    }
    canvas
      ..restore()
      ..drawRRect(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = Colors.white.withValues(alpha: 0.35),
      );
    if (share == 0) return;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(0, bar.top, bar.width * share, bar.bottom),
        Radius.circular(bar.height / 2),
      ),
      Paint()
        ..shader = const LinearGradient(colors: [Color(0xFF8CCBBE), Color(0xFFB9DDE3)])
            .createShader(bar),
    );
    if (share < 1) {
      final x = bar.width * share + 3;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), line..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(_GoalBarPainter oldDelegate) =>
      oldDelegate.share != share || oldDelegate.direction != direction;
}

class _ReadMark extends StatelessWidget {
  const new({required this.read});

  final bool read;

  @override
  Widget build(BuildContext context) => Icon(
    read ? Icons.check_circle_rounded : Icons.circle_outlined,
    color: read ? context.colors.accent : context.colors.outline,
    semanticLabel: read ? Strings.of(context).done : Strings.of(context).notDone,
  );
}

class _AyahCard extends ConsumerWidget {
  const new({required this.item, required this.position, required this.read});

  final int item;
  final int position;
  final bool read;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = Strings.of(context);
    final placed = ref.watch(ayahProvider(position)).value;
    final (tarjumah, language) = ref.watch(
      settingsProvider.select((s) => (s.tarjumah, s.tarjumahLanguage)),
    );
    return GlassCard(
      onTap: () => Navigator.of(context).push(ReadingScreen.route(item: item)),
      child: Row(
        children: [
          IconDisc(filled: !read, child: PlainNumber(item + 1)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  placed == null ? '' : strings.place(placed.ref),
                  style: context.text.titleMedium,
                ),
                SizedBox(
                  width: double.infinity,
                  child: InLanguage(
                    language,
                    builder: (context) => Text(
                      _withoutNotes(placed?.ayah.tarjumahs[(language, tarjumah)] ?? ''),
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
          _ReadMark(read: read),
        ],
      ),
    );
  }

  static String _withoutNotes(String text) => text.replaceAll(RegExp(r'\[\d+\]'), ' ');
}

class _HadithCard extends ConsumerWidget {
  const new({required this.index, required this.read});

  final int index;
  final bool read;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = Strings.of(context);
    final hadith = ref.watch(hadithsProvider).value?[index];
    final language = ref.watch(settingsProvider.select((s) => s.tarjumahLanguage));
    return GlassCard(
      onTap: () => Navigator.of(context).push(ReadingScreen.route(item: Progress.hadithItem)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconDisc(filled: !read, child: const Icon(Icons.wb_twilight_rounded, size: 22)),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  hadith == null ? '' : strings.reference(hadith),
                  style: context.text.titleMedium,
                ),
              ),
              _ReadMark(read: read),
            ],
          ),
          const SizedBox(height: 12),
          InLanguage(
            language,
            builder: (context) => Container(
              width: double.infinity,
              padding: const EdgeInsetsDirectional.only(start: 14),
              decoration: const BoxDecoration(
                border: BorderDirectional(start: BorderSide(color: AppColors.blue, width: 2.5)),
              ),
              child: Text(
                hadith == null ? '' : reminderText(hadith, language),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodyLarge!.copyWith(color: context.colors.textBody),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
