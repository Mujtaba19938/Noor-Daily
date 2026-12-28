import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noor_daily/app.dart';
import 'package:noor_daily/data/store.dart';
import 'package:noor_daily/l10n/strings.dart';
import 'package:noor_daily/services/android_reminders.dart';
import 'package:noor_daily/services/github_updates.dart';
import 'package:noor_daily/services/no_recordings.dart';
import 'package:noor_daily/services/no_reminders.dart';
import 'package:noor_daily/services/no_updates.dart';
import 'package:noor_daily/services/phone_narrator.dart';
import 'package:noor_daily/services/silent_narrator.dart';
import 'package:noor_daily/services/stored_recordings.dart';
import 'package:noor_daily/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(_fontLicences);
  final store = Store(await SharedPreferences.getInstance());
  final strings = lookupStrings(Locale(store.readSettings().language.name));
  final onPhone = defaultTargetPlatform == TargetPlatform.android && !kIsWeb;
  final reminders = onPhone ? AndroidReminders(channelName: strings.channelName) : NoReminders();
  final narrator = onPhone
      ? await PhoneNarrator.open(channelName: strings.listeningChannel)
      : SilentNarrator();
  runApp(
    ProviderScope(
      // The texts are inside the app, so trying again by itself won't help.
      retry: (_, _) => null,
      overrides: [
        storeProvider.overrideWithValue(store),
        reminderGatewayProvider.overrideWithValue(reminders),
        narratorProvider.overrideWithValue(narrator),
        recordingsProvider.overrideWithValue(
          onPhone ? StoredRecordings(PhoneNarrator.recordingsFolder) : NoRecordings(),
        ),
        updatesProvider.overrideWithValue(onPhone ? GitHubUpdates() : NoUpdates()),
        if (onPhone) fullScreenProvider.overrideWithValue(_fullScreen),
      ],
      child: const NoorDailyApp(),
    ),
  );
}

void _fullScreen(bool on) =>
    unawaited(const MethodChannel('com.noordaily.app/phone').invokeMethod<void>('fullScreen', on));

Stream<LicenseEntry> _fontLicences() async* {
  for (final font in ['amiri', 'amiriquran', 'notonastaliqurdu', 'notosans', 'urbanist']) {
    yield LicenseEntryWithLineBreaks([
      font,
    ], await rootBundle.loadString('assets/fonts/$font-OFL.txt'));
  }
}
