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
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _PillNavigation(
                      selected: _page,
                      onSelected: (page) => setState(() => _page = page),
                    ),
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
            for (final (index, (icon, title)) in [
              (Icons.home_outlined, strings.home),
              (Icons.donut_large_rounded, strings.progress),
              (Icons.tune_rounded, strings.settings),
            ].indexed)
              Flexible(
                child: _Tab(
                  icon: icon,
                  title: title,
                  selected: index == selected,
                  onTap: () => onSelected(index),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const new({required this.icon, required this.title, required this.selected, required this.onTap});

  final IconData icon;
  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.onColour : AppColors.night;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: !selected
            ? Colors.transparent
            : dark
            ? AppColors.night
            : AppColors.tealDeep,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 92, minHeight: 54),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 23, color: color),
                  // With large text the bar must not cover the page.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      title,
                      maxLines: 1,
                      textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
                      style: context.text.bodySmall!.copyWith(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        fontVariations: const [FontVariation('wght', 700)],
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
