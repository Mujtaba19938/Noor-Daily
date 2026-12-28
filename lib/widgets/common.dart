import 'package:material_ui/material_ui.dart';
import 'package:noor_daily/domain/settings.dart';
import 'package:noor_daily/l10n/strings.dart';
import 'package:noor_daily/theme/app_theme.dart';

/// A translucent card, tappable if [onTap] is given.
class GlassCard extends StatelessWidget {
  const new({required this.child, this.onTap, this.padding = const EdgeInsets.all(16), super.key});

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surface.withValues(alpha: 0.82),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(24),
      side: BorderSide(color: context.colors.outline, width: 0.8),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    ),
  );
}

/// The wide rounded button for a page's main action.
class PillButton extends StatelessWidget {
  const new({
    required this.label,
    required this.onPressed,
    this.icon,
    this.translucent = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  /// For use on a coloured card.
  final bool translucent;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      child: Material(
        color: Colors.transparent,
        shape: StadiumBorder(
          side: BorderSide(color: Colors.white.withValues(alpha: translucent ? 0.45 : 0.3)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            color: translucent ? AppColors.night.withValues(alpha: 0.25) : null,
            gradient: translucent
                ? null
                : const LinearGradient(colors: [AppColors.tealDeep, AppColors.blue]),
          ),
          child: InkWell(
            onTap: onPressed,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 54),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 20, color: AppColors.onColour),
                      const SizedBox(width: 10),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        style: context.text.labelLarge!.copyWith(color: AppColors.onColour),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// A round outlined icon button.
class RoundButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.selected = false,
    super.key,
  });

  final IconData icon;

  /// Read out by screen readers.
  final String label;
  final VoidCallback? onPressed;
  final bool selected;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onPressed,
    tooltip: label,
    isSelected: selected,
    icon: Icon(icon, size: 21),
    style: IconButton.styleFrom(
      fixedSize: const Size.square(48),
      foregroundColor: selected ? context.colors.gold : context.colors.text,
      backgroundColor: context.colors.surface.withValues(alpha: 0.7),
      side: BorderSide(color: context.colors.outline),
    ),
  );
}

/// The gradient disc that carries an icon in cards.
class IconDisc extends StatelessWidget {
  const new({required this.child, this.size = 44, this.filled = true, super.key});

  final Widget child;
  final double size;
  final bool filled;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: filled ? null : Border.all(color: context.colors.outline),
      gradient: filled
          ? const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.teal, AppColors.blue],
            )
          : null,
    ),
    child: DefaultTextStyle.merge(
      style: TextStyle(color: filled ? AppColors.onColour : context.colors.text),
      child: IconTheme.merge(
        data: IconThemeData(color: filled ? AppColors.onColour : context.colors.text),
        child: child,
      ),
    ),
  );
}

class SectionTitle extends StatelessWidget {
  const new(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(4, 24, 4, 12),
    child: Semantics(header: true, child: Text(text, style: context.text.titleLarge)),
  );
}

/// Shown when a text in the app can't be opened.
class LoadError extends StatelessWidget {
  const new({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(Strings.of(context).loadFailed, textAlign: TextAlign.center),
          TextButton(onPressed: onRetry, child: Text(Strings.of(context).retry)),
        ],
      ),
    ),
  );
}

class Loading extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(
      padding: EdgeInsets.all(24),
      child: SizedBox.square(dimension: 26, child: CircularProgressIndicator(strokeWidth: 2.5)),
    ),
  );
}

/// A number in a disc or grid. Nastaliq digits sit too low for that.
class PlainNumber extends StatelessWidget {
  const new(this.number, {super.key});

  final int number;

  @override
  Widget build(BuildContext context) =>
      Text('$number', style: appText(Language.en, 16, weight: 600, height: 1.1));
}
