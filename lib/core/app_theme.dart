import 'package:material_ui/material_ui.dart';

class LeccionPalette {
  const LeccionPalette({
    required this.isDark,
    required this.bgTop,
    required this.bgBottom,
    required this.cardBg,
    required this.cardSolid,
    required this.softPanel,
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.textPrimary,
    required this.textSecondary,
    required this.borderColor,
    required this.inputBg,
    required this.inputBorder,
    required this.questionBg,
    required this.verseBgStart,
    required this.verseBgEnd,
    required this.introBgStart,
    required this.introBgEnd,
    required this.quoteBgStart,
    required this.quoteBgEnd,
    required this.morningStart,
    required this.morningEnd,
    required this.eveningStart,
    required this.eveningEnd,
  });

  final bool isDark;
  final Color bgTop;
  final Color bgBottom;
  final Color cardBg;
  final Color cardSolid;
  final Color softPanel;
  final Color primary;
  final Color secondary;
  final Color accent;
  final Color textPrimary;
  final Color textSecondary;
  final Color borderColor;
  final Color inputBg;
  final Color inputBorder;
  final Color questionBg;
  final Color verseBgStart;
  final Color verseBgEnd;
  final Color introBgStart;
  final Color introBgEnd;
  final Color quoteBgStart;
  final Color quoteBgEnd;
  final Color morningStart;
  final Color morningEnd;
  final Color eveningStart;
  final Color eveningEnd;

  String get backgroundAsset => isDark
      ? 'assets/images/study_bg_dark.jpg'
      : 'assets/images/study_bg_light.jpg';

  static const LeccionPalette light = LeccionPalette(
    isDark: false,
    bgTop: Color(0xFFFBF7EE),
    bgBottom: Color(0xFFF3EAD8),
    cardBg: Color(0xEBFFFDF9),
    cardSolid: Color(0xFFFFFDF9),
    softPanel: Color(0xCCF7F0E3),
    primary: Color(0xFF182948),
    secondary: Color(0xFFC47B2B),
    accent: Color(0xFF256F63),
    textPrimary: Color(0xFF182948),
    textSecondary: Color(0xFF53627A),
    borderColor: Color(0x1E182948),
    inputBg: Color(0xF5FFFFFF),
    inputBorder: Color(0x2E182948),
    questionBg: Color(0xE8F8F2E7),
    verseBgStart: Color(0xFFF9F4EA),
    verseBgEnd: Color(0xFFEDE4D2),
    introBgStart: Color(0xFFFDF6EB),
    introBgEnd: Color(0xFFF6E7D0),
    quoteBgStart: Color(0xFFFDF8F0),
    quoteBgEnd: Color(0xFFF5EBDC),
    morningStart: Color(0xFFFFF9EE),
    morningEnd: Color(0xFFF9EBD2),
    eveningStart: Color(0xFFEEF4FC),
    eveningEnd: Color(0xFFE0EAF7),
  );

  static const LeccionPalette dark = LeccionPalette(
    isDark: true,
    bgTop: Color(0xFF0B1220),
    bgBottom: Color(0xFF070B15),
    cardBg: Color(0xE6121C31),
    cardSolid: Color(0xFF121C31),
    softPanel: Color(0xD917243D),
    primary: Color(0xFFFFFFFF),
    secondary: Color(0xFFDFA14B),
    accent: Color(0xFF45A697),
    textPrimary: Color(0xFFF1F5F9),
    textSecondary: Color(0xFF9EADC4),
    borderColor: Color(0x1CFFFFFF),
    inputBg: Color(0xEA17233C),
    inputBorder: Color(0x2BFFFFFF),
    questionBg: Color(0xD9192642),
    verseBgStart: Color(0xFF16233A),
    verseBgEnd: Color(0xFF1D2E49),
    introBgStart: Color(0xFF1B2844),
    introBgEnd: Color(0xFF243558),
    quoteBgStart: Color(0xFF1B283F),
    quoteBgEnd: Color(0xFF22324D),
    morningStart: Color(0xFF272116),
    morningEnd: Color(0xFF352B1C),
    eveningStart: Color(0xFF16243D),
    eveningEnd: Color(0xFF1E3154),
  );

  static ThemeData buildThemeData(bool isDark) {
    final p = isDark ? dark : light;
    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: p.bgTop,
      colorScheme: ColorScheme(
        brightness: isDark ? Brightness.dark : Brightness.light,
        primary: p.secondary,
        onPrimary: isDark ? const Color(0xFF0B1220) : Colors.white,
        secondary: p.accent,
        onSecondary: Colors.white,
        error: const Color(0xFFDC2626),
        onError: Colors.white,
        surface: p.cardSolid,
        onSurface: p.textPrimary,
      ),
      dividerColor: p.borderColor,
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF13203A),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
    );
  }
}
