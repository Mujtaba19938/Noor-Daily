import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noor_daily/data/models.dart';
import 'package:noor_daily/features/labels.dart';
import 'package:noor_daily/l10n/strings.dart';
import 'package:noor_daily/state.dart';
import 'package:noor_daily/theme/app_theme.dart';
import 'package:noor_daily/theme/night_sky.dart';
import 'package:noor_daily/widgets/common.dart';

/// Lets the reader choose a surah and then an ayah.
Future<AyahRef?> pickPlace(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute<AyahRef>(builder: (_) => const _SurahScreen()));

class _SurahScreen extends ConsumerStatefulWidget {
  const new();

  @override
  ConsumerState<_SurahScreen> createState() => _SurahScreenState();
}

class _SurahScreenState extends ConsumerState<_SurahScreen> {
  String _query = '';

  static String _plain(String text) => text.toLowerCase().replaceAll(RegExp("[-'’ ]"), '');

  bool _matches(Surah surah) {
    final query = _plain(_query);
    if (int.tryParse(query) case final number?) return surah.id == number;
    return [
      surah.name,
      surah.arabic,
      surah.meaning,
      surah.meaningUr,
    ].any((name) => _plain(name).contains(query));
  }

  Future<void> _choose(Surah surah) async {
    final number = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _AyahSheet(surah),
    );
    if (number != null && mounted) Navigator.of(context).pop(AyahRef(surah, number));
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final language = strings.language;
    final all = ref.watch(surahsProvider);
    final shown = [...?all.value?.surahs.where(_matches)];
    return Scaffold(
      body: NightSky(
        child: SafeArea(
          child: Column(
            children: [
              PageHeader(strings.chooseSurah),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
                child: TextField(
                  onChanged: (query) => setState(() => _query = query),
                  style: context.text.bodyLarge,
                  decoration: InputDecoration(
                    hintText: strings.searchSurah,
                    hintStyle: context.text.bodyMedium!.copyWith(color: context.colors.textSoft),
                    prefixIcon: const Icon(Icons.search_rounded),
                    filled: true,
                    fillColor: context.colors.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: BorderSide(color: context.colors.outline),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: switch (all) {
                  AsyncValue(hasValue: true) when shown.isEmpty => Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(strings.noSurah, style: context.text.bodyMedium),
                  ),
                  AsyncValue(hasValue: true) => ListView.separated(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                    itemCount: shown.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, index) {
                      final surah = shown[index];
                      return GlassCard(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        onTap: () => _choose(surah),
                        child: Row(
                          children: [
                            IconDisc(filled: false, child: PlainNumber(surah.id)),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(surah.nameIn(language), style: context.text.titleMedium),
                                  Text(
                                    '${surah.meaningIn(language)} · '
                                    '${strings.ayahCount(surah.ayahs)}',
                                    style: context.text.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  AsyncValue(hasError: true) => LoadError(
                    onRetry: () => ref.invalidate(surahsProvider),
                  ),
                  _ => const Loading(),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AyahSheet extends StatelessWidget {
  const new(this.surah);

  final Surah surah;

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.6,
        child: Column(
          children: [
            Text(surah.nameIn(strings.language), style: context.text.titleLarge),
            Text(strings.chooseAyah, style: context.text.bodySmall),
            const SizedBox(height: 12),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 64,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemCount: surah.ayahs,
                itemBuilder: (_, index) => Semantics(
                  button: true,
                  label: strings.ayah(index + 1),
                  excludeSemantics: true,
                  child: Material(
                    color: context.colors.surfaceRaised,
                    borderRadius: BorderRadius.circular(16),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => Navigator.of(context).pop(index + 1),
                      child: Center(child: PlainNumber(index + 1)),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A back button and a title.
class PageHeader extends StatelessWidget {
  const new(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
    child: Row(
      children: [
        RoundButton(
          icon: Icons.arrow_back_rounded,
          label: Strings.of(context).back,
          onPressed: () => Navigator.of(context).pop(),
        ),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: context.text.titleLarge, textAlign: TextAlign.center),
          ),
        ),
        const SizedBox(width: 48),
      ],
    ),
  );
}
