import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'ink_colors.dart';

/// 墨界主题 — 极简主义赛博水墨 (Cyber-Ink Minimalism)
class InkTheme {
  InkTheme._();

  static ThemeData get dark {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: InkColors.xuan,
      colorScheme: const ColorScheme.dark(
        primary: InkColors.liujin,
        secondary: InkColors.dai,
        surface: InkColors.xuan,
        onPrimary: InkColors.xuan,
        onSecondary: InkColors.su,
        onSurface: InkColors.su,
      ),
      textTheme: _buildTextTheme(),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      useMaterial3: true,
    );
  }

  /// 西文: Cormorant Garamond (标题) + SF Pro (正文)
  /// 中文: 系统默认（实际项目中替换为瘦金体/方正极细体）
  static TextTheme _buildTextTheme() {
    final headingStyle = GoogleFonts.cormorantGaramond(
      color: InkColors.su,
      fontWeight: FontWeight.w300,
    );

    return TextTheme(
      displayLarge: headingStyle.copyWith(fontSize: 48, letterSpacing: 2),
      displayMedium: headingStyle.copyWith(fontSize: 36, letterSpacing: 1.5),
      displaySmall: headingStyle.copyWith(fontSize: 28, letterSpacing: 1),
      headlineLarge: headingStyle.copyWith(fontSize: 24),
      headlineMedium: headingStyle.copyWith(fontSize: 20),
      headlineSmall: headingStyle.copyWith(fontSize: 18),
      titleLarge: headingStyle.copyWith(fontSize: 22, fontWeight: FontWeight.w400),
      bodyLarge: GoogleFonts.notoSansSc(
        color: InkColors.su,
        fontSize: 16,
        fontWeight: FontWeight.w200,
        height: 1.8,
      ),
      bodyMedium: GoogleFonts.notoSansSc(
        color: InkColors.su,
        fontSize: 14,
        fontWeight: FontWeight.w200,
        height: 1.6,
      ),
      bodySmall: GoogleFonts.notoSansSc(
        color: InkColors.su.withValues(alpha: 0.6),
        fontSize: 12,
        fontWeight: FontWeight.w200,
      ),
      labelLarge: GoogleFonts.cormorantGaramond(
        color: InkColors.liujin,
        fontSize: 14,
        letterSpacing: 2,
      ),
    );
  }
}
