import 'package:flutter/material.dart';

/// 创意库色彩系统
/// 黑白为主 + 珊瑚红 #FF5533 强调色贯穿全局
class AppColors {
  // ─── 强调色 ───
  static const Color accent = Color(0xFFFF5533);
  static const Color accentLight = Color(0xFFFF7755);
  static const Color accentDark = Color(0xFFCC4411);

  // ─── 深色模式 ───
  static const Color darkBg = Color(0xFF0A0A0A);
  static const Color darkSurface = Color(0xFF141414);
  static const Color darkDivider = Color(0xFF2A2A2A);
  static const Color darkTextPrimary = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0xFF888888);
  static const Color darkCard = Color(0xFF1A1A1A);

  // ─── 浅色模式 ───
  static const Color lightBg = Color(0xFFFFFFFF);
  static const Color lightSurface = Color(0xFFF5F5F5);
  static const Color lightDivider = Color(0xFFE0E0E0);
  static const Color lightTextPrimary = Color(0xFF0A0A0A);
  static const Color lightTextSecondary = Color(0xFF888888);
  static const Color lightCard = Color(0xFFF5F5F5);
}
