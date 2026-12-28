import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noor_daily/data/content.dart';
import 'package:noor_daily/data/models.dart';
import 'package:noor_daily/data/store.dart';
import 'package:noor_daily/domain/day.dart';
import 'package:noor_daily/domain/progress.dart';
import 'package:noor_daily/domain/settings.dart';
import 'package:noor_daily/l10n/strings.dart';
import 'package:noor_daily/services/narrator.dart';
import 'package:noor_daily/services/recordings.dart';
import 'package:noor_daily/services/reminder_gateway.dart';
import 'package:noor_daily/services/reminder_plan.dart';
import 'package:noor_daily/services/reminder_sync.dart';
import 'package:noor_daily/services/reminder_text.dart';
import 'package:noor_daily/services/updates.dart';

// Provided at start-up, and replaced by fakes in tests.
final storeProvider = Provider<Store>((_) => throw UnimplementedError());
final reminderGatewayProvider = Provider<ReminderGateway>((_) => throw UnimplementedError());
final narratorProvider = Provider<Narrator>((_) => throw UnimplementedError());
final recordingsProvider = Provider<Recordings>((_) => throw UnimplementedError());
final updatesProvider = Provider<Updates>((_) => throw UnimplementedError());

/// Hides or shows the navigation bar of the phone. Nothing to do elsewhere.
final fullScreenProvider = Provider<void Function(bool on)>((_) => (_) {});
final clockProvider = Provider<DateTime Function()>((_) => DateTime.now);
final contentProvider = Provider<Content>((_) => Content(rootBundle));

final surahsProvider = FutureProvider((ref) => ref.watch(contentProvider).surahs());
final urduVoiceProvider = FutureProvider((ref) => ref.watch(contentProvider).voice());
final hadithsProvider = FutureProvider((ref) => ref.watch(contentProvider).hadiths());

typedef PlacedAyah = ({AyahRef ref, Ayah ayah});

/// The ayah at a position in the whole Quran.
final ayahProvider = FutureProvider.autoDispose.family<PlacedAyah, int>((ref, position) async {
  final place = (await ref.watch(surahsProvider.future)).at(position);
  return (ref: place, ayah: await ref.watch(contentProvider).ayah(place));
});

final tafsirProvider = FutureProvider.autoDispose.family<Tafsir?, (int, Language)>((
  ref,
  key,
) async {
  final (position, language) = key;
  final place = (await ref.watch(surahsProvider.future)).at(position);
  return await ref.watch(contentProvider).tafsir(place, language);
});

final settingsProvider = NotifierProvider<SettingsController, Settings>(SettingsController.new);

class SettingsController extends Notifier<Settings> {
  @override
  Settings build() => ref.watch(storeProvider).readSettings();

  Future<void> change(Settings Function(Settings) update) {
    state = update(state);
    return ref.read(storeProvider).writeSettings(state);
  }
}

final progressProvider = NotifierProvider<ProgressController, Progress>(ProgressController.new);

class ProgressController extends Notifier<Progress> {
  Day get _today => Day.of(ref.read(clockProvider)());

  @override
  Progress build() => ref.watch(storeProvider).readProgress().openOn(_today);

  /// Opens the next set if a new day has started since the last one.
  Future<void> refresh() => _set(state.openOn(_today));
  Future<void> markRead(int item) => _set(state.markRead(item, _today));
  Future<void> moveTo(int position) => _set(state.moveTo(position));
  Future<void> toggleSaved(String key) => _set(state.toggleSaved(key));

  Future<void> _set(Progress next) async {
    if (identical(next, state)) return;
    state = next;
    await ref.read(storeProvider).writeProgress(next);
  }
}

final reminderAccessProvider = FutureProvider((ref) => ref.watch(reminderGatewayProvider).access());

final reminderServiceProvider = Provider(ReminderService.new);

/// Keeps the phone's reminders in step with progress and settings.
class ReminderService {
  new(this._ref);

  final Ref _ref;
  Future<void> _last = Future.value();

  /// Runs one at a time, so that two quick changes can't interleave.
  Future<void> refresh() => _last = _last.then((_) => _refresh(), onError: (_) => _refresh());

  Future<void> _refresh() async {
    final settings = _ref.read(settingsProvider);
    if (!settings.onboarded) return;
    final hadiths = await _ref.read(hadithsProvider.future);
    final strings = lookupStrings(Locale(settings.language.name));
    final plan = planReminders(_ref.read(progressProvider), settings, _ref.read(clockProvider)());
    await syncReminders(_ref.read(reminderGatewayProvider), [
      for (final reminder in plan)
        (
          id: reminder.id,
          at: reminder.at,
          title: switch (reminder.kind) {
            ReminderKind.daily => strings.reminderTitle,
            ReminderKind.nudge => strings.nudgeTitle,
          },
          body: reminderText(hadiths[reminder.hadith], settings.tarjumahLanguage),
        ),
    ]);
  }
}
