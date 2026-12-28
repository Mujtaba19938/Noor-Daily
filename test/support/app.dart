import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noor_daily/app.dart';
import 'package:noor_daily/data/store.dart';
import 'package:noor_daily/domain/progress.dart';
import 'package:noor_daily/domain/settings.dart';
import 'package:noor_daily/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_content.dart';
import 'fake_narrator.dart';
import 'fake_recordings.dart';
import 'fake_reminders.dart';
import 'fake_updates.dart';

/// The whole app on a fake phone.
class TestPhone {
  new(this.tester);

  final WidgetTester tester;
  final reminders = FakeReminders();
  final content = FakeContent();
  final narrator = FakeNarrator();
  final recordings = FakeRecordings();
  final updates = FakeUpdates();
  DateTime now = DateTime(2027, 1, 5, 7);

  /// What the app last asked of the phone; null if it never did.
  bool? fullScreen;
  late Store store;

  Future<void> start({
    Settings settings = const Settings(onboarded: true),
    Progress? progress,
    Size size = const Size(393, 852),
    double textScale = 1,
    double navigationBar = 0,
  }) async {
    tester.view
      ..physicalSize = size * 3
      ..devicePixelRatio = 3
      ..padding = FakeViewPadding(bottom: navigationBar * 3)
      ..viewPadding = FakeViewPadding(bottom: navigationBar * 3);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    SharedPreferences.setMockInitialValues({});
    store = Store(await SharedPreferences.getInstance());
    await store.writeSettings(settings);
    if (progress != null) await store.writeProgress(progress);
    await open();
  }

  /// Starts the app again with what it had stored.
  Future<void> open() async {
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        retry: (_, _) => null,
        overrides: [
          storeProvider.overrideWithValue(store),
          contentProvider.overrideWithValue(content),
          reminderGatewayProvider.overrideWithValue(reminders),
          narratorProvider.overrideWithValue(narrator),
          recordingsProvider.overrideWithValue(recordings),
          updatesProvider.overrideWithValue(updates),
          clockProvider.overrideWithValue(() => now),
          fullScreenProvider.overrideWithValue((on) => fullScreen = on),
        ],
        child: const NoorDailyApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> resume() async {
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
  }

  Future<void> tap(Finder finder) async {
    await tester.ensureVisible(finder.first);
    await tester.pumpAndSettle();
    await tester.tap(finder.first);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(String text) => tap(find.text(text));
  Future<void> tapTooltip(String text) => tap(find.byTooltip(text));

  /// Opens a main page by its title in the bottom bar, which lies over the page.
  Future<void> tapTab(String title) => tap(find.widgetWithText(InkWell, title).last);

  Future<void> scrollTo(Finder finder) async {
    await tester.scrollUntilVisible(finder, 250, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
  }
}
