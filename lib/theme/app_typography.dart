import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// 创意库排版系统 V2
/// 三套字族协奏：Space Grotesk（display 大标题）+ Inter（body 正文）
/// + JetBrains Mono（数字/标签），用强烈的字号对比制造 editorial 张力
class AppTypography {
  static TextStyle get displayHero => GoogleFonts.spaceGrotesk(
        fontSize: 88,
        fontWeight: FontWeight.w700,
        letterSpacing: -3.5,
        height: 0.95,
      );

  static TextStyle get displayLarge => GoogleFonts.spaceGrotesk(
        fontSize: 52,
        fontWeight: FontWeight.w700,
        letterSpacing: -2,
        height: 1.0,
      );

  static TextStyle get displayMedium => GoogleFonts.spaceGrotesk(
        fontSize: 36,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.4,
        height: 1.05,
      );

  static TextStyle get displaySmall => GoogleFonts.spaceGrotesk(
        fontSize: 26,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.8,
        height: 1.15,
      );

  static TextStyle get headline => GoogleFonts.spaceGrotesk(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.4,
        height: 1.2,
      );

  static TextStyle get title => GoogleFonts.inter(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        height: 1.25,
      );

  static TextStyle get subtitle => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: -0.1,
        height: 1.3,
      );

  static TextStyle get body => GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.55,
      );

  static TextStyle get bodySmall => GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w400,
        height: 1.45,
      );

  /// 标签——用等宽字体，制造"刻印"感
  static TextStyle get label => GoogleFonts.jetBrainsMono(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.2,
        height: 1.2,
      );

  static TextStyle get caption => GoogleFonts.inter(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.3,
        height: 1.2,
      );

  /// 数字专用——等宽，避免点赞数变化时抖动
  static TextStyle get number => GoogleFonts.jetBrainsMono(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        height: 1.1,
      );

  /// 大数字——用于统计
  static TextStyle get numberLarge => GoogleFonts.spaceGrotesk(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -1,
        height: 1.0,
      );

  static TextTheme textTheme({required bool isDark}) {
    final primary = AppColors.textPrimaryFor(isDark);
    final secondary = AppColors.textSecondaryFor(isDark);
    final tertiary = AppColors.textTertiaryFor(isDark);

    return TextTheme(
      displayLarge: displayLarge.copyWith(color: primary),
      displayMedium: displayMedium.copyWith(color: primary),
      displaySmall: displaySmall.copyWith(color: primary),
      headlineLarge: headline.copyWith(color: primary),
      headlineMedium: title.copyWith(color: primary),
      titleLarge: displaySmall.copyWith(color: primary),
      titleMedium: title.copyWith(color: primary),
      titleSmall: subtitle.copyWith(color: primary),
      bodyLarge: body.copyWith(color: primary),
      bodyMedium: body.copyWith(color: primary),
      bodySmall: bodySmall.copyWith(color: tertiary),
      labelLarge: label.copyWith(color: primary),
      labelMedium: label.copyWith(color: secondary),
      labelSmall: caption.copyWith(color: tertiary),
    );
  }
}
