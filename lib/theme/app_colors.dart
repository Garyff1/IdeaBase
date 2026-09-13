import 'package:flutter/material.dart';

/// 创意库色彩系统
/// 现代杂志风：带蓝调深色背景 + 珊瑚红主色 + 暖色辅助 + 多层级表面
class AppColors {
  // ─── 强调色 ───
  static const Color accent = Color(0xFFFF5533);
  static const Color accentLight = Color(0xFFFF8B5C);
  static const Color accentDark = Color(0xFFCC4411);
  // 渐变伴侣色（用于按钮/封面渐变）
  static const Color accentWarm = Color(0xFFFFB347);
  static const Color accentRose = Color(0xFFFF6B6B);

  // ─── 深色模式：带蓝调，更有质感 ───
  static const Color darkBg = Color(0xFF0B0C10);
  static const Color darkSurface = Color(0xFF15171D);
  static const Color darkSurfaceElevated = Color(0xFF1C1F27);
  static const Color darkSurfaceVariant = Color(0xFF23262F);
  static const Color darkDivider = Color(0xFF2A2D36);
  static const Color darkTextPrimary = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0xFF9CA3AF);
  static const Color darkTextTertiary = Color(0xFF6B7280);
  static const Color darkCard = Color(0xFF15171D);

  // ─── 浅色模式：更柔和的米白 ───
  static const Color lightBg = Color(0xFFFAFAF8);
  static const Color lightSurface = Color(0xFFF1F1EE);
  static const Color lightSurfaceElevated = Color(0xFFFFFFFF);
  static const Color lightDivider = Color(0xFFE5E5E0);
  static const Color lightTextPrimary = Color(0xFF1A1B1E);
  static const Color lightTextSecondary = Color(0xFF6B7280);
  static const Color lightTextTertiary = Color(0xFF9CA3AF);
  static const Color lightCard = Color(0xFFFFFFFF);

  // ─── 分类色彩（更柔和、可搭配渐变）───
  static const Map<String, List<Color>> categoryGradients = {
    '设计': [Color(0xFFFF5533), Color(0xFFFF8B5C)],
    '技术': [Color(0xFF3A7BFF), Color(0xFF56CCF2)],
    '文字': [Color(0xFFF2A65A), Color(0xFFFFD166)],
    '视觉': [Color(0xFF8B5CF6), Color(0xFFB794F4)],
    '商业': [Color(0xFF10B981), Color(0xFF6EE7B7)],
    '艺术': [Color(0xFFEC4899), Color(0xFFF472B6)],
    '音乐': [Color(0xFFFF7A45), Color(0xFFFFB347)],
    '教育': [Color(0xFF06B6D4), Color(0xFF67E8F9)],
    '生活': [Color(0xFF84CC16), Color(0xFFBEF264)],
    '科学': [Color(0xFF3B82F6), Color(0xFF60A5FA)],
  };

  static List<Color> gradientForCategory(String category) {
    return categoryGradients[category] ?? const [accent, accentLight];
  }
}
