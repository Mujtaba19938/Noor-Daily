import 'package:material_ui/material_ui.dart';
import 'package:noor_daily/domain/settings.dart';

/// The colours of the dark or the light mode.
class AppColors {
  const new _({
    required this.page,
    required this.pageTop,
    required this.star,
    required this.surface,
    required this.surfaceRaised,
    required this.outline,
    required this.accent,
    required this.gold,
    required this.text,
    required this.textSoft,
    required this.textBody,
    required this.scene,
  });

  factory of(Brightness brightness) => brightness == Brightness.dark ? dark : light;

  static const dark = AppColors._(
    page: night,
    pageTop: Color(0xFF012A40),
    star: Color(0xFFBFE3EE),
    surface: Color(0xFF0B2230),
    surfaceRaised: Color(0xFF12303F),
    outline: Color(0xFF24495B),
    accent: Color(0xFF8FE0D0),
    gold: brightGold,
    text: onColour,
    textSoft: Color(0xFFA9C0CC),
    textBody: Color(0xFFDAE6EC),
    scene: (
      ground: Color(0xFF00263B),
      sky: [Color(0xFF064A72), Color(0xFF053F62)],
      inside: [Color(0xFF0F5676), Color(0xFF24677F)],
      arch: [Color(0xFF14577A), Color(0xFF3C86A3), Color(0xFF7FC0D6)],
    ),
  );

  static const light = AppColors._(
    page: Color(0xFFF2F8F9),
    pageTop: Color(0xFFCFE8EE),
    star: Color(0xFF4E9DB5),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFDFEBEF),
    outline: Color(0xFFBDD2DA),
    accent: Color(0xFF14695F),
    gold: Color(0xFF855500),
    text: Color(0xFF0B2A38),
    textSoft: Color(0xFF47616E),
    textBody: Color(0xFF1C3A47),
    scene: (
      ground: Color(0xFFF2F8F9),
      sky: [Color(0xFF8CC7DB), Color(0xFFB9DFE9)],
      inside: [Color(0xFF5FAFC9), Color(0xFFA5D5E2)],
      arch: [Color(0xFF6FB3CB), Color(0xFFD8EDF3), Color(0xFFFFFFFF)],
    ),
  );

  // The same in both modes.
  static const night = Color(0xFF00121D);
  static const teal = Color(0xFF2F9B8C);
  static const tealDeep = Color(0xFF1F7F78);
  static const blue = Color(0xFF2B7090);
  static const brightGold = Color(0xFFF2C879);

  /// Text and icons on teal, blue or night.
  static const onColour = Color(0xFFF4F9FB);

  final Color page;
  final Color pageTop;
  final Color star;
  final Color surface;
  final Color surfaceRaised;
  final Color outline;
  final Color accent;
  final Color gold;
  final Color text;
  final Color textSoft;

  /// For long texts, a little softer than [text].
  final Color textBody;

  /// Of the drawn mosque. The arch goes from its shadow to its bright edge.
  final ({Color ground, List<Color> sky, List<Color> inside, List<Color> arch}) scene;
}

abstract final class AppFonts {
  static const latin = 'Urbanist';
  static const urdu = 'NotoNastaliqUrdu';
  static const arabic = 'Amiri';
  static const quran = 'AmiriQuran';
  static const marks = 'NotoSansMarks';
}

/// Text in the current language. Nastaliq needs smaller letters and more room.
/// Without a [color] it takes that of its surroundings.
TextStyle appText(
  Language language,
  double size, {
  int weight = 500,
  Color? color,
  double? height,
}) {
  final urdu = language == Language.ur;
  return TextStyle(
    fontFamily: urdu ? AppFonts.urdu : AppFonts.latin,
    fontFamilyFallback: const [AppFonts.arabic, AppFonts.latin, AppFonts.urdu, AppFonts.marks],
    fontSize: urdu ? size * 0.88 : size,
    height: urdu ? 2.1 : height ?? 1.3,
    fontWeight: FontWeight.values[weight ~/ 100 - 1],
    fontVariations: [FontVariation('wght', weight.toDouble())],
    color: color,
    decoration: TextDecoration.none,
  );
}

final _themes = <(Language, Brightness), ThemeData>{};

ThemeData appTheme(Language language, Brightness brightness) =>
    _themes[(language, brightness)] ??= _appTheme(language, brightness);

ThemeData _appTheme(Language language, Brightness brightness) {
  final colors = AppColors.of(brightness);
  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: language == Language.ur ? AppFonts.urdu : AppFonts.latin,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.teal,
      brightness: brightness,
      primary: colors.accent,
      onPrimary: colors.page,
      surface: colors.surface,
      onSurface: colors.text,
      onSurfaceVariant: colors.textSoft,
      outline: colors.outline,
    ),
  );
  return base.copyWith(
    scaffoldBackgroundColor: colors.page,
    textTheme: base.textTheme.copyWith(
      displaySmall: appText(language, 30, weight: 700, height: 1.18, color: colors.text),
      headlineSmall: appText(language, 23, weight: 700, height: 1.2, color: colors.text),
      titleLarge: appText(language, 20, weight: 700, color: colors.text),
      titleMedium: appText(language, 17, weight: 600, color: colors.text),
      titleSmall: appText(language, 15, weight: 600, color: colors.text),
      bodyLarge: appText(language, 17, height: 1.55, color: colors.text),
      bodyMedium: appText(language, 15, height: 1.45, color: colors.text),
      bodySmall: appText(language, 13.5, color: colors.textSoft),
      labelLarge: appText(language, 16, weight: 600, color: colors.text),
    ),
    switchTheme: SwitchThemeData(
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? AppColors.teal : colors.page,
      ),
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? AppColors.onColour : colors.textSoft,
      ),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: AppColors.teal,
      inactiveTrackColor: colors.outline,
      thumbColor: brightness == Brightness.dark ? AppColors.onColour : AppColors.tealDeep,
    ),
    bottomSheetTheme: BottomSheetThemeData(backgroundColor: colors.surface),
  );
}

extension AppThemeContext on BuildContext {
  TextTheme get text => Theme.of(this).textTheme;
  AppColors get colors => AppColors.of(Theme.of(this).brightness);
}

/// Gives a text its own language's letters and direction, whatever the
/// language of the app is.
class InLanguage extends StatelessWidget {
  const new(this.language, {required this.builder, super.key});

  final Language language;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => Theme(
    data: appTheme(language, Theme.of(context).brightness),
    child: Directionality(
      textDirection: language == Language.ur ? TextDirection.rtl : TextDirection.ltr,
      child: Builder(builder: builder),
    ),
  );
}

/// For what lies on a coloured card, which looks the same in both modes.
class OnColour extends StatelessWidget {
  const new({required this.language, required this.builder, super.key});

  final Language language;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => Theme(
    data: appTheme(language, Brightness.dark),
    child: Builder(builder: builder),
  );
}
