import 'package:material_ui/material_ui.dart';
import 'package:noor_daily/features/progress/progress_page.dart';
import 'package:noor_daily/features/settings/settings_page.dart';
import 'package:noor_daily/features/today/home_page.dart';
import 'package:noor_daily/l10n/strings.dart';
import 'package:noor_daily/theme/app_theme.dart';
import 'package:noor_daily/theme/night_sky.dart';

/// The three main pages, with the floating navigation over them.
class Shell extends StatefulWidget {
  const new({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _page = 0;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _page == 0,
    onPopInvokedWithResult: (popped, _) {
      if (!popped) setState(() => _page = 0);
    },
    child: Scaffold(
      body: NightSky(
        child: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              switch (_page) {
                0 => HomePage(onOpenReminders: () => setState(() => _page = 2)),
                1 => const ProgressPage(),
                _ => const SettingsPage(),
              },
              Align(
                alignment: Alignment.bottomCenter,
                child: SafeArea(
                  top: false,
                  minimum: const EdgeInsets.only(bottom: 16),
                  child: _PillNavigation(
                    selected: _page,
                    onSelected: (page) => setState(() => _page = page),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _PillNavigation extends StatelessWidget {
  const new({required this.selected, required this.onSelected});

  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    return Material(
      color: Colors.white,
      elevation: 10,
      shadowColor: Colors.black,
      shape: const StadiumBorder(),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (index, (icon, label)) in [
              (Icons.home_outlined, strings.home),
              (Icons.donut_large_rounded, strings.progress),
              (Icons.tune_rounded, strings.settings),
            ].indexed)
              Semantics(
                selected: index == selected,
                child: IconButton(
                  onPressed: () => onSelected(index),
                  tooltip: label,
                  icon: Icon(icon, size: 25),
                  style: IconButton.styleFrom(
                    fixedSize: const Size(60, 50),
                    foregroundColor: index == selected ? AppColors.text : AppColors.night,
                    backgroundColor: index == selected ? AppColors.night : Colors.transparent,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
