import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor_daily/domain/settings.dart';

import '../support/app.dart';

void main() {
  testWidgets("the phone's navigation bar stays unless the reader hides it", (tester) async {
    final phone = TestPhone(tester);
    await phone.start(size: const Size(393, 2200));
    expect(phone.fullScreen, isFalse);
    // Android keeps its buttons readable over the page.
    expect(SystemChrome.latestStyle!.systemNavigationBarContrastEnforced, isTrue);

    await phone.tapTab('Settings');
    await phone.tapText('Full screen');
    expect(phone.fullScreen, isTrue);
    expect(phone.store.readSettings().fullScreen, isTrue);
    expect(SystemChrome.latestStyle!.systemNavigationBarContrastEnforced, isFalse);

    await phone.tapText('Full screen');
    expect(phone.fullScreen, isFalse);
    expect(phone.store.readSettings().fullScreen, isFalse);
  });

  testWidgets('the choice holds when the app is opened again or returned to', (tester) async {
    final phone = TestPhone(tester);
    await phone.start(settings: const Settings(onboarded: true, fullScreen: true));
    expect(phone.fullScreen, isTrue);

    // Android may have made a new window meanwhile, with its bar.
    phone.fullScreen = null;
    await phone.resume();
    expect(phone.fullScreen, isTrue);
  });
}
