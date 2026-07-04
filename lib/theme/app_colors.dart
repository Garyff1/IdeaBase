import 'package:flutter/material.dart';

/// 创意库色彩系统 V2
/// 珊瑚红主色 + 多色"情绪光"辅助，深空黑底 + 极光氛围
class AppColors {
  // ─── 主品牌 ───
  static const Color accent = Color(0xFFFF5533);
  static const Color accentLight = Color(0xFFFF8866);
  static const Color accentDark = Color(0xFFCC3311);

  // ─── 辅助强调色（情绪光谱） ───
  static const Color violet = Color(0xFF7C5CFF);
  static const Color mint = Color(0xFF00E5A8);
  static const Color amber = Color(0xFFFFB627);
  static const Color sky = Color(0xFF33A0FF);
  static const Color rose = Color(0xFFFF66AA);

  // ─── 深色模式 ───
  static const Color darkBg = Color(0xFF08080C);
  static const Color darkBgElevated = Color(0xFF11111A);
  static const Color darkSurface = Color(0xFF1A1A26);
  static const Color darkSurfaceElevated = Color(0xFF242432);
  static const Color darkGlass = Color(0x14FFFFFF); // 8% 白
  static const Color darkDivider = Color(0xFF26263A);
  static const Color darkTextPrimary = Color(0xFFFAFAFC);
  static const Color darkTextSecondary = Color(0xFF8E8EA0);
  static const Color darkTextTertiary = Color(0xFF56566A);

  // ─── 浅色模式 ───
  static const Color lightBg = Color(0xFFFAFAFC);
  static const Color lightBgElevated = Color(0xFFFFFFFF);
  static const Color lightSurface = Color(0xFFF1F1F6);
  static const Color lightGlass = Color(0x66FFFFFF);
  static const Color lightDivider = Color(0xFFE5E5EC);
  static const Color lightTextPrimary = Color(0xFF0A0A0F);
  static const Color lightTextSecondary = Color(0xFF6B6B7B);
  static const Color lightTextTertiary = Color(0xFFA0A0AE);

  // ─── 工具方法 ───
  static Color bgFor(bool isDark) => isDark ? darkBg : lightBg;
  static Color bgElevatedFor(bool isDark) =>
      isDark ? darkBgElevated : lightBgElevated;
  static Color surfaceFor(bool isDark) => isDark ? darkSurface : lightSurface;
  static Color dividerFor(bool isDark) =>
      isDark ? darkDivider : lightDivider;
  static Color textPrimaryFor(bool isDark) =>
      isDark ? darkTextPrimary : lightTextPrimary;
  static Color textSecondaryFor(bool isDark) =>
      isDark ? darkTextSecondary : lightTextSecondary;
  static Color textTertiaryFor(bool isDark) =>
      isDark ? darkTextTertiary : lightTextTertiary;
}
