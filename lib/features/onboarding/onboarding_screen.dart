import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noor_daily/features/labels.dart';
import 'package:noor_daily/features/settings/place_picker.dart';
import 'package:noor_daily/features/settings/setting_rows.dart';
import 'package:noor_daily/l10n/strings.dart';
import 'package:noor_daily/state.dart';
import 'package:noor_daily/theme/app_theme.dart';
import 'package:noor_daily/theme/mosque_scene.dart';
import 'package:noor_daily/widgets/common.dart';
import 'package:noor_daily/widgets/scene_page.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _page = 0;
  bool _finishing = false;

  Future<void> _finish() async {
    setState(() => _finishing = true);
    try {
      await ref.read(reminderGatewayProvider).requestNotifications();
      ref.invalidate(reminderAccessProvider);
    } finally {
      // Whatever the answer was, the app works; Settings shows the status.
      await ref.read(settingsProvider.notifier).change((s) => s.copyWith(onboarded: true));
    }
  }

  Future<void> _choosePlace() async {
    final place = await pickPlace(context);
    if (place != null) await ref.read(progressProvider.notifier).moveTo(place.position);
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    return PopScope(
      canPop: _page == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) setState(() => _page--);
      },
      child: AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 350),
        child: KeyedSubtree(
          key: ValueKey(_page),
          child: switch (_page) {
            0 => ScenePage(
              view: MosqueView.crescent,
              sceneShare: 0.58,
              title: strings.welcomeTitle,
              body: strings.welcomeBody,
              indicator: const _Dots(0),
              footer: PillButton(
                label: strings.getStarted,
                onPressed: () => setState(() => _page = 1),
              ),
            ),
            1 => ScenePage(
              view: MosqueView.window,
              sceneShare: 0.42,
              title: strings.placeTitle,
              body: strings.placeBody,
              indicator: const _Dots(1),
              footer: _footer(strings.next, () => setState(() => _page = 2)),
              children: [_placeCard(strings)],
            ),
            _ => ScenePage(
              view: MosqueView.dome,
              sceneShare: 0.42,
              title: strings.timeTitle,
              body: strings.timeBody,
              indicator: const _Dots(2),
              footer: _footer(
                strings.allowReminders,
                _finishing ? null : () => unawaited(_finish()),
              ),
              children: [_timeCard(strings)],
            ),
          },
        ),
      ),
    );
  }

  Widget _footer(String label, VoidCallback? onPressed) => Row(
    children: [
      RoundButton(
        icon: Icons.arrow_back_rounded,
        label: Strings.of(context).back,
        onPressed: () => setState(() => _page--),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: PillButton(label: label, onPressed: onPressed),
      ),
    ],
  );

  Widget _placeCard(Strings strings) {
    final settings = ref.watch(settingsProvider);
    final position = ref.watch(progressProvider.select((p) => p.ayahs.first));
    final placed = ref.watch(ayahProvider(position)).value;
    return GlassCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          ChoiceRow(
            title: strings.languageLabel,
            choices: languageNames,
            selected: settings.language,
            onSelected: (language) => ref
                .read(settingsProvider.notifier)
                .change(
                  (s) => s.copyWith(
                    language: language,
                    tarjumahLanguage: language,
                    tafsirLanguage: language,
                  ),
                ),
          ),
          SettingRow(
            title: strings.startFrom,
            body: placed == null ? '' : strings.place(placed.ref),
            icon: Icons.menu_book_rounded,
            trailing: Icon(Icons.chevron_right_rounded, color: context.colors.textSoft),
            onTap: () => unawaited(_choosePlace()),
          ),
        ],
      ),
    );
  }

  Widget _timeCard(Strings strings) {
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    return GlassCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          TimeRow(
            title: strings.dailyReminder,
            icon: Icons.notifications_none_rounded,
            value: settings.reminder,
            onChanged: (time) => controller.change((s) => s.copyWith(reminder: time)),
          ),
          SwitchRow(
            title: strings.eveningNudge,
            body: strings.eveningNudgeBody,
            icon: Icons.nights_stay_outlined,
            value: settings.nudgeOn,
            onChanged: (on) => controller.change((s) => s.copyWith(nudgeOn: on)),
          ),
        ],
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const new(this.current);

  final int current;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < 3; i++)
        Container(
          width: i == current ? 22 : 7,
          height: 7,
          margin: const EdgeInsets.symmetric(horizontal: 2.5),
          decoration: BoxDecoration(
            color: i == current ? AppColors.blue : context.colors.text,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
    ],
  );
}
