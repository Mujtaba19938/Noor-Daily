import 'package:material_ui/material_ui.dart';
import 'package:noor_daily/domain/settings.dart';

abstract final class AppColors {
  static const night = Color(0xFF00121D);
  static const dusk = Color(0xFF00304A);
  static const horizon = Color(0xFF05466B);
  static const surface = Color(0xFF0B2230);
  static const surfaceRaised = Color(0xFF12303F);
  static const outline = Color(0xFF24495B);
  static const teal = Color(0xFF2F9B8C);
  static const tealDeep = Color(0xFF1F7F78);
  static const blue = Color(0xFF2B7090);
  static const mint = Color(0xFF8FE0D0);
  static const gold = Color(0xFFF2C879);
  static const text = Color(0xFFF4F9FB);
  static const textSoft = Color(0xFFA9C0CC);
}

abstract final class AppFonts {
  static const latin = 'Urbanist';
  static const urdu = 'NotoNastaliqUrdu';
  static const arabic = 'Amiri';
  static const quran = 'AmiriQuran';
  static const marks = 'NotoSansMarks';
}

/// Text in the current language. Nastaliq needs smaller letters and more room.
TextStyle appText(
  Language language,
  double size, {
  int weight = 500,
  Color color = AppColors.text,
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

final _themes = <Language, ThemeData>{};

ThemeData appTheme(Language language) => _themes[language] ??= _appTheme(language);

ThemeData _appTheme(Language language) {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: language == Language.ur ? AppFonts.urdu : AppFonts.latin,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.teal,
      brightness: Brightness.dark,
      primary: AppColors.mint,
      onPrimary: AppColors.night,
      surface: AppColors.surface,
      onSurface: AppColors.text,
      onSurfaceVariant: AppColors.textSoft,
      outline: AppColors.outline,
    ),
  );
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.night,
    textTheme: base.textTheme.copyWith(
      displaySmall: appText(language, 30, weight: 700, height: 1.18),
      headlineSmall: appText(language, 23, weight: 700, height: 1.2),
      titleLarge: appText(language, 20, weight: 700),
      titleMedium: appText(language, 17, weight: 600),
      titleSmall: appText(language, 15, weight: 600),
      bodyLarge: appText(language, 17, height: 1.55),
      bodyMedium: appText(language, 15, height: 1.45),
      bodySmall: appText(language, 13.5, color: AppColors.textSoft),
      labelLarge: appText(language, 16, weight: 600),
    ),
    switchTheme: SwitchThemeData(
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? AppColors.teal : AppColors.night,
      ),
      thumbColor: const WidgetStatePropertyAll(AppColors.text),
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: AppColors.teal,
      inactiveTrackColor: AppColors.outline,
      thumbColor: AppColors.text,
    ),
    bottomSheetTheme: const BottomSheetThemeData(backgroundColor: AppColors.surface),
  );
}

extension AppThemeContext on BuildContext {
  TextTheme get text => Theme.of(this).textTheme;
}

/// Gives a text its own language's letters and direction, whatever the
/// language of the app is.
class InLanguage extends StatelessWidget {
  const new(this.language, {required this.builder, super.key});

  final Language language;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => Theme(
    data: appTheme(language),
    child: Directionality(
      textDirection: language == Language.ur ? TextDirection.rtl : TextDirection.ltr,
      child: Builder(builder: builder),
    ),
  );
}
