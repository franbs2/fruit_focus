import 'package:material_ui/material_ui.dart';

/// Shared color tokens for Light and Dark themes across Desktop & Web.
class AppThemeColors {
  const AppThemeColors({
    required this.isDark,
    required this.windowBg,
    required this.cardBg,
    required this.inputBg,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.pillBg,
    required this.pillText,
    required this.hoverBadgeBg,
    required this.hoverBadgeText,
  });

  final bool isDark;
  final Color windowBg;
  final Color cardBg;
  final Color inputBg;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color pillBg;
  final Color pillText;
  final Color hoverBadgeBg;
  final Color hoverBadgeText;

  static const dark = AppThemeColors(
    isDark: true,
    windowBg: Color(0xFF14151B),
    cardBg: Color(0xFF1A1C24),
    inputBg: Color(0xFF1D1F28),
    border: Color(0xFF272A36),
    textPrimary: Color(0xFFF3F4F8),
    textSecondary: Color(0xFF8C91A6),
    pillBg: Color(0xD914151B),
    pillText: Color(0xFFF3F4F8),
    hoverBadgeBg: Color(0xBD121318),
    hoverBadgeText: Colors.white,
  );

  static const light = AppThemeColors(
    isDark: false,
    windowBg: Color(0xFFFAF8F5),
    cardBg: Color(0xFFFFFFFF),
    inputBg: Color(0xFFF3EFEA),
    border: Color(0xFFE8E2D9),
    textPrimary: Color(0xFF1F2421),
    textSecondary: Color(0xFF525B56),
    pillBg: Color(0xEBFAF8F5),
    pillText: Color(0xFF1F2421),
    hoverBadgeBg: Color(0xDEFFFFFF),
    hoverBadgeText: Color(0xFF1F2421),
  );

  static AppThemeColors of(bool isDarkMode) => isDarkMode ? dark : light;
}
