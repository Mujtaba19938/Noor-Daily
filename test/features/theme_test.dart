import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noor_daily/domain/settings.dart';
import 'package:noor_daily/features/theme_reveal.dart';
import 'package:noor_daily/features/today/home_page.dart';

import '../support/app.dart';

void main() {
  Brightness shown(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(HomePage))).brightness;
  final circle = find.byKey(ThemeReveal.circle);

  testWidgets('a circle reveals the light mode, and the choice is kept', (tester) async {
    final phone = TestPhone(tester);
    await phone.start();
    expect(shown(tester), Brightness.dark);
    expect(circle, findsNothing);

    await tester.tap(find.byTooltip('Light mode'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(circle, findsOneWidget);
    expect(shown(tester), Brightness.light);
    expect(phone.store.readSettings().dark, isFalse);
    await tester.pumpAndSettle();
    expect(circle, findsNothing);

    await phone.open();
    expect(shown(tester), Brightness.light);
    await phone.tapTooltip('Dark mode');
    expect(shown(tester), Brightness.dark);
    expect(circle, findsNothing);
  });

  testWidgets('settings change it too, from any page', (tester) async {
    final phone = TestPhone(tester);
    await phone.start(size: const Size(393, 2000));
    await phone.tapTab('Settings');
    await phone.tapText('Light');
    expect(phone.store.readSettings().dark, isFalse);
    // Choosing the same again changes nothing.
    await phone.tapText('Light');
    expect(phone.store.readSettings().dark, isFalse);
    await phone.tapText('Dark');
    expect(phone.store.readSettings().dark, isTrue);
  });

  testWidgets('without the circle if the phone is set to fewer animations', (tester) async {
    final phone = TestPhone(tester);
    await phone.start();
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Light mode'));
    await tester.pump();
    await tester.pump();
    expect(circle, findsNothing);
    expect(shown(tester), Brightness.light);
  });

  testWidgets("the phone's own icons stay readable", (tester) async {
    final phone = TestPhone(tester);
    await phone.start(settings: const Settings(onboarded: true, dark: false));
    expect(SystemChrome.latestStyle!.statusBarIconBrightness, Brightness.dark);
    await phone.tapTooltip('Dark mode');
    expect(SystemChrome.latestStyle!.statusBarIconBrightness, Brightness.light);
  });
}
