import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noor_daily/features/onboarding/onboarding_screen.dart';
import 'package:noor_daily/features/reading/reading_screen.dart';
import 'package:noor_daily/features/shell.dart';
import 'package:noor_daily/features/theme_reveal.dart';
import 'package:noor_daily/features/updates/update_check.dart';
import 'package:noor_daily/features/voice/voice_library.dart';
import 'package:noor_daily/l10n/strings.dart';
import 'package:noor_daily/state.dart';
import 'package:noor_daily/theme/app_theme.dart';

class NoorDailyApp extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<NoorDailyApp> createState() => _NoorDailyAppState();
}

class _NoorDailyAppState extends ConsumerState<NoorDailyApp> {
  final _navigator = GlobalKey<NavigatorState>();
  late final AppLifecycleListener _lifecycle;
  late final StreamSubscription<void> _taps;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refresh);
    final gateway = ref.read(reminderGatewayProvider);
    _taps = gateway.taps.listen((_) => _openReading());
    unawaited(
      gateway.openedFromReminder().then((opened) {
        if (opened && mounted) _openReading();
      }),
    );
    _applyFullScreen();
    unawaited(ref.read(reminderServiceProvider).refresh());
    // Not while the first page is being built.
    unawaited(Future(_checkForUpdate));
    unawaited(Future(_keepVoice));
  }

  void _applyFullScreen() => ref.read(fullScreenProvider)(ref.read(settingsProvider).fullScreen);

  Future<void> _checkForUpdate() async {
    if (!mounted || !ref.read(settingsProvider).onboarded) return;
    await ref.read(updateCheckProvider.notifier).checkQuietly();
  }

  /// Downloads the recordings of the next ayahs, if the reader wants that.
  Future<void> _keepVoice() async {
    if (!mounted || !ref.read(settingsProvider).onboarded) return;
    await ref.read(voiceLibraryProvider.notifier).keepAhead();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    unawaited(_taps.cancel());
    super.dispose();
  }

  /// The day, the permissions or the time zone may have changed meanwhile.
  void _refresh() {
    // Android may have made a new window, which has the bar again.
    _applyFullScreen();
    unawaited(ref.read(progressProvider.notifier).refresh());
    ref.invalidate(reminderAccessProvider);
    unawaited(ref.read(reminderServiceProvider).refresh());
    unawaited(_checkForUpdate());
    unawaited(_keepVoice());
  }

  void _changed() {
    unawaited(ref.read(reminderServiceProvider).refresh());
    unawaited(_keepVoice());
  }

  void _openReading() {
    if (!ref.read(settingsProvider).onboarded) return;
    unawaited(ref.read(progressProvider.notifier).refresh());
    _navigator.currentState?.popUntil((route) => route.isFirst);
    _navigator.currentState?.push(ReadingScreen.route());
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..listen(progressProvider, (_, _) => _changed())
      ..listen(settingsProvider, (_, _) => _changed())
      ..listen(settingsProvider.select((s) => s.fullScreen), (_, _) => _applyFullScreen());
    final (language, onboarded, dark, fullScreen) = ref.watch(
      settingsProvider.select((s) => (s.language, s.onboarded, s.dark, s.fullScreen)),
    );
    return AnnotatedRegion(
      value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
        statusBarColor: Colors.transparent,
        // When this bar is hidden and swiped in, it must not be a strip of
        // another colour. When it stays, Android keeps it readable.
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: dark ? Brightness.light : Brightness.dark,
        systemNavigationBarContrastEnforced: !fullScreen,
      ),
      child: MaterialApp(
        navigatorKey: _navigator,
        debugShowCheckedModeBanner: false,
        onGenerateTitle: (context) => Strings.of(context).appName,
        theme: appTheme(language, dark ? Brightness.dark : Brightness.light),
        // The circle shows the change instead.
        themeAnimationStyle: AnimationStyle.noAnimation,
        builder: (_, child) => ThemeReveal(child: child!),
        locale: Locale(language.name),
        supportedLocales: Strings.supportedLocales,
        localizationsDelegates: const [Strings.delegate, ...GlobalMaterialLocalizations.delegates],
        home: onboarded ? const Shell() : const OnboardingScreen(),
      ),
    );
  }
}
