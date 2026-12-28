import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noor_daily/domain/progress.dart';
import 'package:noor_daily/features/labels.dart';
import 'package:noor_daily/features/listening/listen_bar.dart';
import 'package:noor_daily/features/listening/listening.dart';
import 'package:noor_daily/features/reading/completion_screen.dart';
import 'package:noor_daily/features/reading/item_views.dart';
import 'package:noor_daily/l10n/strings.dart';
import 'package:noor_daily/state.dart';
import 'package:noor_daily/theme/app_theme.dart';
import 'package:noor_daily/theme/night_sky.dart';
import 'package:noor_daily/widgets/common.dart';

/// Today's three ayahs and hadith, one at a time.
class ReadingScreen extends ConsumerStatefulWidget {
  const new({this.item, super.key});

  /// The item to open, or the first unread one.
  final int? item;

  static Route<void> route({int? item}) => MaterialPageRoute(
    settings: const RouteSettings(name: 'reading'),
    builder: (_) => ReadingScreen(item: item),
  );

  @override
  ConsumerState<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends ConsumerState<ReadingScreen> {
  late int _item = widget.item ?? _firstUnread(ref.read(progressProvider)) ?? 0;
  late final _pages = PageController(initialPage: _item);

  static int? _firstUnread(Progress progress) {
    for (var item = 0; item < Progress.itemsPerDay; item++) {
      if (!progress.isRead(item)) return item;
    }
    return null;
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    final before = ref.read(progressProvider);
    unawaited(HapticFeedback.selectionClick());
    unawaited(ref.read(progressProvider.notifier).markRead(_item));
    final progress = ref.read(progressProvider);
    if (progress.isComplete && !before.isComplete) {
      await Navigator.of(context).pushReplacement(CompletionScreen.route());
    } else if (_item < Progress.itemsPerDay - 1) {
      _show(_item + 1);
    } else if (_firstUnread(progress) case final unread?) {
      _show(unread);
    } else {
      Navigator.of(context).pop();
    }
  }

  void _show(int item) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(item);
      return;
    }
    _pages.animateToPage(
      item,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final progress = ref.watch(progressProvider);
    final isHadith = _item == Progress.hadithItem;
    final title = isHadith
        ? strings.hadith
        : switch (ref.watch(ayahProvider(progress.ayahs[_item]))) {
            AsyncValue(:final value?) => strings.place(value.ref),
            _ => '',
          };
    final last = _item == Progress.itemsPerDay - 1;
    final action = PillButton(
      icon: progress.isRead(_item) ? null : Icons.check_rounded,
      label: !progress.isRead(_item)
          ? strings.markRead
          : last
          ? strings.finish
          : strings.nextItem,
      onPressed: _continue,
    );

    return Scaffold(
      body: NightSky(
        child: SafeArea(
          child: Column(
            children: [
              ReadingHeader(
                title: title,
                savedKey: isHadith ? 'h${progress.hadith}' : 'q${progress.ayahs[_item]}',
              ),
              _Steps(current: _item, progress: progress, onSelected: _show),
              Expanded(
                child: PageView.builder(
                  controller: _pages,
                  itemCount: Progress.itemsPerDay,
                  onPageChanged: (item) {
                    ref.read(listeningProvider.notifier).stop();
                    setState(() => _item = item);
                  },
                  itemBuilder: (_, item) => item == Progress.hadithItem
                      ? HadithView(progress.hadith)
                      : AyahView(progress.ayahs[item], key: ValueKey(progress.ayahs[item])),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
                child: isHadith ? action : ListenBar(progress.ayahs[_item], action: action),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The back button, title and bookmark above a text.
class ReadingHeader extends ConsumerWidget {
  const new({required this.title, required this.savedKey, super.key});

  final String title;
  final String savedKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = Strings.of(context);
    final saved = ref.watch(progressProvider.select((p) => p.saved.contains(savedKey)));
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Row(
        children: [
          RoundButton(
            icon: Icons.arrow_back_rounded,
            label: strings.back,
            onPressed: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: context.text.titleMedium, textAlign: TextAlign.center),
            ),
          ),
          RoundButton(
            icon: saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            label: saved ? strings.unsave : strings.save,
            selected: saved,
            onPressed: () => ref.read(progressProvider.notifier).toggleSaved(savedKey),
          ),
        ],
      ),
    );
  }
}

class _Steps extends StatelessWidget {
  const new({required this.current, required this.progress, required this.onSelected});

  final int current;
  final Progress progress;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: [
          for (var item = 0; item < Progress.itemsPerDay; item++)
            Expanded(
              child: Semantics(
                button: true,
                selected: item == current,
                label:
                    '${strings.stepOf(item + 1, Progress.itemsPerDay)}, '
                    '${progress.isRead(item) ? strings.done : strings.notDone}',
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => onSelected(item),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 21),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      height: 6,
                      decoration: BoxDecoration(
                        color: progress.isRead(item)
                            ? AppColors.teal
                            : item == current
                            ? context.colors.text
                            : context.colors.outline,
                        borderRadius: BorderRadius.circular(3),
                        border: item == current && progress.isRead(item)
                            ? Border.all(color: context.colors.accent)
                            : null,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
