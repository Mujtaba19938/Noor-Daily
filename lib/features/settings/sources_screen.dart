import 'package:material_ui/material_ui.dart';
import 'package:noor_daily/features/settings/place_picker.dart';
import 'package:noor_daily/features/settings/setting_rows.dart';
import 'package:noor_daily/l10n/strings.dart';
import 'package:noor_daily/theme/app_theme.dart';
import 'package:noor_daily/theme/night_sky.dart';
import 'package:noor_daily/widgets/common.dart';

class SourcesScreen extends StatelessWidget {
  const new({super.key});

  static Route<void> route() => MaterialPageRoute(builder: (_) => const SourcesScreen());

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    return Scaffold(
      body: NightSky(
        child: SafeArea(
          child: Column(
            children: [
              PageHeader(strings.sources),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
                  children: [
                    for (final (title, body) in [
                      (strings.sourcesQuran, strings.sourcesQuranBody),
                      (strings.sourcesRecitation, strings.sourcesRecitationBody),
                      (strings.tarjumah, strings.sourcesTarjumahBody),
                      (strings.tafsir, strings.sourcesTafsirBody),
                      (strings.sourcesVoice, strings.sourcesVoiceBody),
                      (strings.hadith, strings.sourcesHadithBody),
                    ]) ...[
                      GlassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title, style: context.text.titleMedium),
                            const SizedBox(height: 4),
                            Text(body, style: context.text.bodyMedium),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 8, 4, 16),
                      child: Text(strings.sourcesNote, style: context.text.bodySmall),
                    ),
                    GlassCard(
                      padding: EdgeInsets.zero,
                      child: SettingRow(
                        title: strings.licences,
                        icon: Icons.description_outlined,
                        onTap: () =>
                            showLicensePage(context: context, applicationName: strings.appName),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
