import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noor_daily/domain/day.dart';
import 'package:noor_daily/l10n/strings.dart';
import 'package:noor_daily/state.dart';
import 'package:noor_daily/theme/app_theme.dart';
import 'package:noor_daily/theme/mosque_scene.dart';
import 'package:noor_daily/widgets/common.dart';
import 'package:noor_daily/widgets/scene_page.dart';

/// Shown once the day's fourth item is read.
class CompletionScreen extends ConsumerWidget {
  const new({super.key});

  static Route<void> route() => MaterialPageRoute(builder: (_) => const CompletionScreen());

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = Strings.of(context);
    final progress = ref.watch(progressProvider);
    final streak = progress.streakOn(Day.of(ref.watch(clockProvider)()));
    final khatm = progress.finishesQuran;
    return ScenePage(
      view: MosqueView.crescent,
      title: khatm ? strings.khatmTitle : strings.completeTitle,
      body: khatm ? strings.khatmBody : strings.completeBody,
      footer: PillButton(
        label: strings.backHome,
        onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
      ),
      children: [
        Center(
          child: GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.local_fire_department_rounded, color: AppColors.gold),
                const SizedBox(width: 10),
                Text('${strings.streakLabel}: ${strings.days(streak)}'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
