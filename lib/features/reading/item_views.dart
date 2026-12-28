import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noor_daily/data/models.dart';
import 'package:noor_daily/domain/settings.dart';
import 'package:noor_daily/features/labels.dart';
import 'package:noor_daily/features/listening/listening.dart';
import 'package:noor_daily/features/reading/rich_texts.dart';
import 'package:noor_daily/features/reading/tafsir_preview.dart';
import 'package:noor_daily/l10n/strings.dart';
import 'package:noor_daily/state.dart';
import 'package:noor_daily/theme/app_theme.dart';
import 'package:noor_daily/widgets/common.dart';

const _pagePadding = EdgeInsets.fromLTRB(20, 8, 20, 28);

/// An ayah with its tarjumah and tafsir.
class AyahView extends ConsumerStatefulWidget {
  const new(this.position, {super.key});

  /// The place in the whole Quran, from 0.
  final int position;

  @override
  ConsumerState<AyahView> createState() => _AyahViewState();
}

class _AyahViewState extends ConsumerState<AyahView> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final (tarjumahLanguage, language) = ref.watch(
      settingsProvider.select((s) => (s.tarjumahLanguage, s.tafsirLanguage)),
    );
    final shown = shownTarjumahProvider(widget.position);
    final tafsirKey = (widget.position, language);
    final tafsir = ref.watch(tafsirProvider(tafsirKey));

    return switch (ref.watch(ayahProvider(widget.position))) {
      AsyncValue(:final value?) => _page(context, value, [
        _TarjumahCard(
          ayah: value.ayah,
          language: tarjumahLanguage,
          selected: ref.watch(shown),
          onSelected: ref.read(shown.notifier).choose,
        ),
        ...switch (tafsir) {
          AsyncValue(hasValue: true, :final value) => _tafsir(context, value, language),
          AsyncValue(hasError: true) => [
            LoadError(onRetry: () => ref.invalidate(tafsirProvider(tafsirKey))),
          ],
          _ => [const Loading()],
        },
      ]),
      AsyncValue(hasError: true) => LoadError(
        onRetry: () => ref
          ..invalidate(surahsProvider)
          ..invalidate(ayahProvider(widget.position)),
      ),
      _ => const Loading(),
    };
  }

  Widget _page(BuildContext context, PlacedAyah placed, List<Widget> below) {
    final surah = placed.ref.surah;
    final first = placed.ref.number == 1;
    final scale = ref.watch(settingsProvider.select((s) => s.arabicScale));
    final children = [
      if (first) _SurahHeading(surah),
      if (first && surah.id != 1 && surah.id != 9)
        // The bismillah that opens the surah is the text of 1:1.
        if (ref.watch(ayahProvider(0)) case AsyncValue(:final value?))
          QuranText(value.ayah.arabic, scale: scale * 0.8),
      Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 20),
        child: QuranText(placed.ayah.arabic, number: placed.ref.number, scale: scale),
      ),
      ...below,
    ];
    // A tafsir can run to hundreds of paragraphs, so they are built lazily.
    return ListView.builder(
      padding: _pagePadding,
      itemCount: children.length,
      itemBuilder: (_, index) => children[index],
    );
  }

  List<Widget> _tafsir(BuildContext context, Tafsir? tafsir, Language language) {
    final strings = Strings.of(context);
    final preview = tafsir == null ? null : previewOf(tafsir.blocks);
    return [
      const SizedBox(height: 26),
      Semantics(
        header: true,
        child: Row(
          children: [
            Icon(Icons.auto_stories_outlined, size: 20, color: context.colors.accent),
            const SizedBox(width: 10),
            Text(strings.tafsir, style: context.text.titleLarge),
          ],
        ),
      ),
      const SizedBox(height: 4),
      if (tafsir == null)
        Text(strings.noTafsir, style: context.text.bodyMedium)
      else ...[
        Text(strings.sourceOf(tafsir), style: context.text.bodySmall),
        const SizedBox(height: 14),
        for (final block in _expanded ? tafsir.blocks : preview ?? tafsir.blocks)
          InLanguage(language, builder: (_) => TafsirBlock(block)),
      ],
      if (preview != null)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () => setState(() => _expanded = !_expanded),
            icon: Icon(_expanded ? Icons.expand_less : Icons.expand_more),
            label: Text(_expanded ? strings.showLess : strings.readFullTafsir),
            style: TextButton.styleFrom(
              foregroundColor: context.colors.accent,
              textStyle: context.text.labelLarge,
              minimumSize: const Size(48, 48),
            ),
          ),
        ),
    ];
  }
}

class _SurahHeading extends StatelessWidget {
  const new(this.surah);

  final Surah surah;

  @override
  Widget build(BuildContext context) {
    final language = Strings.of(context).language;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        children: [
          Text(
            surah.nameIn(language),
            style: context.text.headlineSmall,
            textAlign: TextAlign.center,
          ),
          Text(surah.meaningIn(language), style: context.text.bodySmall),
        ],
      ),
    );
  }
}

class _TarjumahCard extends StatelessWidget {
  const new({
    required this.ayah,
    required this.language,
    required this.selected,
    required this.onSelected,
  });

  final Ayah ayah;
  final Language language;
  final Tarjumah selected;
  final ValueChanged<Tarjumah> onSelected;

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              for (final tarjumah in Tarjumah.values) ...[
                if (tarjumah != Tarjumah.values.first) const SizedBox(width: 8),
                Expanded(
                  child: _Choice(
                    label: strings.tarjumahName(tarjumah),
                    selected: tarjumah == selected,
                    onTap: () => onSelected(tarjumah),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          InLanguage(
            language,
            builder: (context) => Text.rich(
              richSpan(
                ayah.tarjumahs[(language, selected)]!,
                context.text.bodyLarge!.copyWith(
                  fontSize: context.text.bodyLarge!.fontSize! * 1.08,
                ),
                context.colors,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const new({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    inMutuallyExclusiveGroup: true,
    button: true,
    child: Material(
      color: selected ? AppColors.tealDeep : Colors.transparent,
      shape: StadiumBorder(
        side: BorderSide(color: selected ? AppColors.teal : context.colors.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: context.text.titleSmall!.copyWith(
              color: selected ? AppColors.onColour : context.colors.textSoft,
            ),
          ),
        ),
      ),
    ),
  );
}

/// A hadith in Arabic with its translation and reference.
class HadithView extends ConsumerWidget {
  const new(this.index, {super.key});

  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = Strings.of(context);
    final (scale, language) = ref.watch(
      settingsProvider.select((s) => (s.arabicScale, s.tarjumahLanguage)),
    );
    return switch (ref.watch(hadithsProvider)) {
      AsyncValue(:final value?) => ListView(
        padding: _pagePadding,
        children: [
          const SizedBox(height: 8),
          ArabicText(value[index].arabic, scale: scale),
          const SizedBox(height: 22),
          GlassCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.translation,
                  style: context.text.titleSmall!.copyWith(color: context.colors.accent),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: InLanguage(
                    language,
                    builder: (context) =>
                        Text(value[index].textIn(language), style: context.text.bodyLarge),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  strings.reference(value[index]),
                  style: context.text.titleSmall!.copyWith(color: context.colors.gold),
                ),
              ],
            ),
          ),
        ],
      ),
      AsyncValue(hasError: true) => LoadError(onRetry: () => ref.invalidate(hadithsProvider)),
      _ => const Loading(),
    };
  }
}
