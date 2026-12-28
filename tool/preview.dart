// The app in a browser, for tool/screenshots.js. An update is always on offer,
// so that its screens can be photographed too.
import 'dart:async';

import 'package:flutter/scheduler.dart' show timeDilation;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noor_daily/app.dart';
import 'package:noor_daily/data/store.dart';
import 'package:noor_daily/services/no_recordings.dart';
import 'package:noor_daily/services/no_reminders.dart';
import 'package:noor_daily/services/silent_narrator.dart';
import 'package:noor_daily/services/updates.dart';
import 'package:noor_daily/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Slow enough to be photographed on the way.
  if (Uri.base.queryParameters.containsKey('reveal')) timeDilation = 8;
  runApp(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        storeProvider.overrideWithValue(Store(await SharedPreferences.getInstance())),
        reminderGatewayProvider.overrideWithValue(NoReminders()),
        narratorProvider.overrideWithValue(SilentNarrator()),
        recordingsProvider.overrideWithValue(NoRecordings()),
        updatesProvider.overrideWithValue(_Example(Uri.base.queryParameters['update'])),
      ],
      child: const NoorDailyApp(),
    ),
  );
}

/// `?update=slow` stays at 43%, `?update=done` is ready at once.
class _Example implements Updates {
  new(this._kind);

  final String? _kind;

  @override
  Future<String> installedVersion() async => '1.4.0';

  @override
  Future<Update?> find() async =>
      _kind == null ? null : (version: '1.5.0', bytes: 294000000, link: Uri());

  @override
  Future<void> download(Update update, void Function(double share) onProgress) async {
    if (_kind == 'done') return;
    onProgress(0.43);
    await Completer<void>().future;
  }

  @override
  void stop() {}

  @override
  Future<void> install(Update update) async {}
}
