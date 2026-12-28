import 'dart:async';

import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';
import 'package:noor_daily/domain/settings.dart';
import 'package:noor_daily/theme/app_theme.dart';

/// One line of a settings card.
class SettingRow extends StatelessWidget {
  const new({required this.title, this.body, this.icon, this.trailing, this.onTap, super.key});

  final String title;
  final String? body;
  final IconData? icon;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 22, color: context.colors.accent),
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.text.titleSmall),
                  if (body != null) Text(body!, style: context.text.bodySmall),
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 12), trailing!],
          ],
        ),
      ),
    ),
  );
}

class SwitchRow extends StatelessWidget {
  const new({
    required this.title,
    required this.value,
    required this.onChanged,
    this.body,
    this.icon,
    super.key,
  });

  final String title;
  final String? body;
  final IconData? icon;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: SettingRow(
      title: title,
      body: body,
      icon: icon,
      onTap: () => onChanged(!value),
      trailing: Switch(value: value, onChanged: onChanged),
    ),
  );
}

class TimeRow extends StatelessWidget {
  const new({
    required this.title,
    required this.value,
    required this.onChanged,
    this.icon,
    super.key,
  });

  final String title;
  final IconData? icon;
  final TimeOfDayValue value;
  final ValueChanged<TimeOfDayValue> onChanged;

  Future<void> _pick(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: value.hour, minute: value.minute),
    );
    if (picked != null) onChanged(TimeOfDayValue(picked.hour, picked.minute));
  }

  @override
  Widget build(BuildContext context) => SettingRow(
    title: title,
    icon: icon,
    onTap: () => unawaited(_pick(context)),
    trailing: Text(
      formatTime(context, value),
      textDirection: TextDirection.ltr,
      style: appText(Language.en, 17, weight: 600, color: context.colors.accent),
    ),
  );
}

String formatTime(BuildContext context, TimeOfDayValue time) {
  final date = time.on(DateTime(2000));
  return MediaQuery.alwaysUse24HourFormatOf(context)
      ? DateFormat.Hm('en').format(date)
      : DateFormat.jm('en').format(date);
}

/// Two or more choices side by side.
class ChoiceRow<T extends Object> extends StatelessWidget {
  const new({
    required this.title,
    required this.choices,
    required this.selected,
    required this.onSelected,
    this.body,
    super.key,
  });

  final String title;
  final String? body;
  final Map<T, String> choices;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: context.text.titleSmall),
        if (body != null) Text(body!, style: context.text.bodySmall),
        const SizedBox(height: 8),
        SegmentedButton<T>(
          showSelectedIcon: false,
          segments: [
            for (final MapEntry(:key, :value) in choices.entries)
              ButtonSegment(
                value: key,
                label: Text(value, textAlign: TextAlign.center),
              ),
          ],
          selected: {selected},
          onSelectionChanged: (selection) => onSelected(selection.single),
          style: SegmentedButton.styleFrom(
            minimumSize: const Size(48, 48),
            textStyle: context.text.titleSmall,
            foregroundColor: context.colors.textSoft,
            selectedForegroundColor: AppColors.onColour,
            selectedBackgroundColor: AppColors.tealDeep,
            side: BorderSide(color: context.colors.outline),
          ),
        ),
      ],
    ),
  );
}

/// Names the languages in themselves, so that they can always be found.
const languageNames = {Language.en: 'English', Language.ur: 'اردو'};
