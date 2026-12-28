import 'package:flutter_test/flutter_test.dart';
import 'package:noor_daily/data/store.dart';
import 'package:noor_daily/domain/day.dart';
import 'package:noor_daily/domain/progress.dart';
import 'package:noor_daily/domain/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<Store> open([Map<String, Object> values = const {}]) async {
    SharedPreferences.setMockInitialValues(values);
    return Store(await SharedPreferences.getInstance());
  }

  test('a new phone starts at Al-Fatihah with default settings', () async {
    final store = await open();
    expect(store.readProgress().ayahs, [0, 1, 2]);
    expect(store.readSettings().onboarded, isFalse);
  });

  test('keeps progress and settings', () async {
    final store = await open();
    await store.writeProgress(Progress.startingAt(ayah: 40).markRead(0, const Day(5)));
    await store.writeSettings(const Settings(onboarded: true));
    final again = Store(await SharedPreferences.getInstance());
    expect(again.readProgress().ayahs, [40, 41, 42]);
    expect(again.readProgress().isRead(0), isTrue);
    expect(again.readSettings().onboarded, isTrue);
  });

  test('damaged data starts fresh, and the damaged copy is kept', () async {
    final store = await open({'progress': '{broken'});
    expect(store.readProgress().ayahs, [0, 1, 2]);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('progress.damaged'), '{broken');
  });
}
