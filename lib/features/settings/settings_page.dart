import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noor_daily/domain/settings.dart';
import 'package:noor_daily/features/labels.dart';
import 'package:noor_daily/features/reading/rich_texts.dart';
import 'package:noor_daily/features/settings/place_picker.dart';
import 'package:noor_daily/features/settings/setting_rows.dart';
import 'package:noor_daily/features/settings/sources_screen.dart';
import 'package:noor_daily/features/theme_reveal.dart';
import 'package:noor_daily/features/updates/update_views.dart';
import 'package:noor_daily/features/voice/voice_views.dart';
import 'package:noor_daily/l10n/strings.dart';
import 'package:noor_daily/services/reminder_gateway.dart';
import 'package:noor_daily/state.dart';
import 'package:noor_daily/theme/app_theme.dart';
import 'package:noor_daily/widgets/common.dart';

class SettingsPage extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = Strings.of(context);
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    return ListView(
      padding: EdgeInsets.fromLTRB(18, 20, 18, 120 + MediaQuery.viewPaddingOf(context).bottom),
      children: [
        Semantics(
          header: true,
          child: Text(
            strings.settings,
            style: context.text.headlineSmall,
            textAlign: TextAlign.center,
          ),
        ),
        SectionTitle(strings.reminders),
        _SettingsCard([
          SwitchRow(
            title: strings.dailyReminder,
            icon: Icons.notifications_none_rounded,
            value: settings.reminderOn,
            onChanged: (on) => controller.change((s) => s.copyWith(reminderOn: on)),
          ),
          if (settings.reminderOn) ...[
            TimeRow(
              title: strings.time,
              icon: Icons.schedule_rounded,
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
            if (settings.nudgeOn)
              TimeRow(
                title: strings.time,
                icon: Icons.schedule_rounded,
                value: settings.nudge,
                onChanged: (time) => controller.change((s) => s.copyWith(nudge: time)),
              ),
            const _ReminderStatus(),
          ],
        ]),
        SectionTitle(strings.reading),
        _SettingsCard([
          ChoiceRow(
            title: strings.tarjumahLanguage,
            body: strings.tarjumahLanguageBody,
            choices: languageNames,
            selected: settings.tarjumahLanguage,
            onSelected: (language) =>
                controller.change((s) => s.copyWith(tarjumahLanguage: language)),
          ),
          ChoiceRow(
            title: strings.tafsirLanguage,
            choices: languageNames,
            selected: settings.tafsirLanguage,
            onSelected: (language) =>
                controller.change((s) => s.copyWith(tafsirLanguage: language)),
          ),
          ChoiceRow(
            title: strings.preferredTarjumah,
            choices: {for (final t in Tarjumah.values) t: strings.tarjumahName(t)},
            selected: settings.tarjumah,
            onSelected: (tarjumah) => controller.change((s) => s.copyWith(tarjumah: tarjumah)),
          ),
          const VoiceRow(),
          _ArabicSize(
            scale: settings.arabicScale,
            onChanged: (scale) => controller.change((s) => s.copyWith(arabicScale: scale)),
          ),
          const _PlaceRow(),
          ChoiceRow(
            title: strings.appLanguage,
            choices: languageNames,
            selected: settings.language,
            onSelected: (language) => controller.change((s) => s.copyWith(language: language)),
          ),
          ChoiceRow(
            title: strings.appearance,
            choices: {true: strings.dark, false: strings.light},
            selected: settings.dark,
            onSelected: (dark) => changeMode(context, ref, dark: dark),
          ),
          SwitchRow(
            title: strings.fullScreen,
            body: strings.fullScreenBody,
            icon: Icons.fullscreen_rounded,
            value: settings.fullScreen,
            onChanged: (on) => controller.change((s) => s.copyWith(fullScreen: on)),
          ),
        ]),
        SectionTitle(strings.about),
        _SettingsCard([
          const UpdateRow(),
          SettingRow(
            title: strings.sources,
            icon: Icons.menu_book_rounded,
            trailing: Icon(Icons.chevron_right_rounded, color: context.colors.textSoft),
            onTap: () => Navigator.of(context).push(SourcesScreen.route()),
          ),
        ]),
      ],
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const new(this.rows);

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => GlassCard(
    padding: EdgeInsets.zero,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, row) in rows.indexed) ...[
          if (index > 0)
            Divider(
              height: 1,
              thickness: 0.6,
              indent: 16,
              endIndent: 16,
              color: context.colors.outline,
            ),
          row,
        ],
      ],
    ),
  );
}

/// Says whether reminders can arrive, and fixes it if they can't.
class _ReminderStatus extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = Strings.of(context);
    final gateway = ref.read(reminderGatewayProvider);

    Future<void> fix(Future<void> Function() request) async {
      await request();
      ref.invalidate(reminderAccessProvider);
      await ref.read(reminderServiceProvider).refresh();
    }

    return switch (ref.watch(reminderAccessProvider).value) {
      null => const SizedBox.shrink(),
      ReminderAccess.blocked => SettingRow(
        title: strings.notificationsOff,
        body: strings.notificationsOffBody,
        icon: Icons.notifications_off_outlined,
        trailing: Icon(Icons.error_outline_rounded, color: context.colors.gold),
        onTap: () => unawaited(fix(() => gateway.requestNotifications(orOpenSettings: true))),
      ),
      ReminderAccess.inexact => SettingRow(
        title: strings.inexact,
        body: strings.inexactBody,
        icon: Icons.timelapse_rounded,
        trailing: Icon(Icons.error_outline_rounded, color: context.colors.gold),
        onTap: () => unawaited(fix(gateway.requestExactAlarms)),
      ),
      ReminderAccess.ready => SettingRow(
        title: strings.remindersReady,
        body: strings.remindersReadyBody,
        icon: Icons.check_circle_outline_rounded,
      ),
    };
  }
}

class _ArabicSize extends ConsumerWidget {
  const new({required this.scale, required this.onChanged});

  final double scale;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = Strings.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(strings.arabicSize, style: context.text.titleSmall),
          if (ref.watch(ayahProvider(0)).value case final sample?)
            QuranText(sample.ayah.arabic, scale: scale),
          Slider(
            value: scale,
            min: 0.8,
            max: 1.6,
            divisions: 8,
            label: '${(scale * 100).round()}%',
            semanticFormatterCallback: (value) => '${(value * 100).round()}%',
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _PlaceRow extends ConsumerWidget {
  const new();

  Future<void> _change(BuildContext context, WidgetRef ref) async {
    final strings = Strings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final textStyle = context.text.bodyMedium;
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    final place = await pickPlace(context);
    if (place == null) return;
    final finished = ref.read(progressProvider).isComplete;
    await ref.read(progressProvider.notifier).moveTo(place.position);
    final name = strings.place(place);
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        // Above the floating navigation.
        margin: EdgeInsets.fromLTRB(18, 0, 18, 88 + bottom),
        backgroundColor: context.colors.surfaceRaised,
        content: Text(
          style: textStyle,
          finished ? strings.moveTomorrow(name) : strings.moveNow(name),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = Strings.of(context);
    final position = ref.watch(progressProvider.select((p) => p.ayahs.first));
    final placed = ref.watch(ayahProvider(position)).value;
    return SettingRow(
      title: strings.position,
      body: placed == null ? '' : strings.place(placed.ref),
      icon: Icons.bookmark_added_outlined,
      trailing: Icon(Icons.chevron_right_rounded, color: context.colors.textSoft),
      onTap: () => unawaited(_change(context, ref)),
    );
  }
}
