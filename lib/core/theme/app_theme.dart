// lib/core/theme/app_theme.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // ─── Accent ───────────────────────────────────────────────────────────────
  static const cyan = Color(0xFF00D4FF);
  static const cyanDim = Color(0xFF0099BB);
  static const cyanGlow = Color(0x2200D4FF);

  // ─── Dark Theme ───────────────────────────────────────────────────────────
  static const darkBg = Color(0xFF060A0F);
  static const darkSurface = Color(0xFF0D1520);
  static const darkCard = Color(0xFF111D2B);
  static const darkBorder = Color(0xFF1E2D3D);
  static const darkText = Color(0xFFE8F4F8);
  static const darkTextSub = Color(0xFF7A9BB5);
  static const darkTextMuted = Color(0xFF3D5870);

  // ─── Light Theme ──────────────────────────────────────────────────────────
  static const lightBg = Color(0xFFF0F4F8);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightCard = Color(0xFFFAFCFF);
  static const lightBorder = Color(0xFFDDE5EE);
  static const lightText = Color(0xFF0D1520);
  static const lightTextSub = Color(0xFF4A6B85);
  static const lightTextMuted = Color(0xFF8AABBF);

  // ─── Semantic ─────────────────────────────────────────────────────────────
  static const red = Color(0xFFFF3B5C);
  static const green = Color(0xFF00E676);
  static const orange = Color(0xFFFF9500);
  static const yellow = Color(0xFFFFD60A);
}

class AppTheme {
  static ThemeData dark() {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkBg,
      primaryColor: AppColors.cyan,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.cyan,
        secondary: AppColors.cyanDim,
        surface: AppColors.darkSurface,
        background: AppColors.darkBg,
        error: AppColors.red,
      ),
      textTheme: _buildTextTheme(AppColors.darkText, AppColors.darkTextSub),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkBg,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.spaceMono(
          color: AppColors.darkText,
          fontSize: 18,
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
        ),
        iconTheme: const IconThemeData(color: AppColors.darkText),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.darkSurface,
        selectedItemColor: AppColors.cyan,
        unselectedItemColor: AppColors.darkTextMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.darkBorder, width: 1),
        ),
      ),
      dividerColor: AppColors.darkBorder,
      extensions: const [AppThemeExtension.dark()],
    );
  }

  static ThemeData light() {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.lightBg,
      primaryColor: AppColors.cyan,
      colorScheme: const ColorScheme.light(
        primary: AppColors.cyan,
        secondary: AppColors.cyanDim,
        surface: AppColors.lightSurface,
        background: AppColors.lightBg,
        error: AppColors.red,
      ),
      textTheme: _buildTextTheme(AppColors.lightText, AppColors.lightTextSub),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.lightBg,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.spaceMono(
          color: AppColors.lightText,
          fontSize: 18,
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
        ),
        iconTheme: const IconThemeData(color: AppColors.lightText),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.lightSurface,
        selectedItemColor: AppColors.cyan,
        unselectedItemColor: AppColors.lightTextMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: AppColors.lightCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.lightBorder, width: 1),
        ),
      ),
      dividerColor: AppColors.lightBorder,
      extensions: const [AppThemeExtension.light()],
    );
  }

  static TextTheme _buildTextTheme(Color primary, Color secondary) {
    return TextTheme(
      displayLarge: GoogleFonts.playfairDisplay(
          color: primary, fontSize: 48, fontWeight: FontWeight.w900),
      displayMedium: GoogleFonts.playfairDisplay(
          color: primary, fontSize: 36, fontWeight: FontWeight.bold),
      displaySmall: GoogleFonts.playfairDisplay(
          color: primary, fontSize: 28, fontWeight: FontWeight.bold),
      headlineLarge: GoogleFonts.playfairDisplay(
          color: primary, fontSize: 24, fontWeight: FontWeight.bold),
      headlineMedium: GoogleFonts.playfairDisplay(
          color: primary, fontSize: 20, fontWeight: FontWeight.w600),
      headlineSmall: GoogleFonts.playfairDisplay(
          color: primary, fontSize: 18, fontWeight: FontWeight.w600),
      titleLarge: GoogleFonts.dmSans(
          color: primary, fontSize: 16, fontWeight: FontWeight.bold),
      titleMedium: GoogleFonts.dmSans(
          color: primary, fontSize: 14, fontWeight: FontWeight.w600),
      titleSmall: GoogleFonts.dmSans(
          color: secondary, fontSize: 12, fontWeight: FontWeight.w500),
      bodyLarge: GoogleFonts.dmSans(color: primary, fontSize: 16),
      bodyMedium: GoogleFonts.dmSans(color: primary, fontSize: 14),
      bodySmall: GoogleFonts.dmSans(color: secondary, fontSize: 12),
      labelLarge: GoogleFonts.spaceMono(
          color: primary, fontSize: 12, letterSpacing: 1.5),
      labelSmall: GoogleFonts.spaceMono(
          color: secondary, fontSize: 10, letterSpacing: 1.2),
    );
  }
}

// Custom theme extension for extra colors
@immutable
class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  final Color cardBorder;
  final Color textMuted;
  final Color surface2;

  const AppThemeExtension({
    required this.cardBorder,
    required this.textMuted,
    required this.surface2,
  });

  const AppThemeExtension.dark()
      : cardBorder = AppColors.darkBorder,
        textMuted = AppColors.darkTextMuted,
        surface2 = AppColors.darkCard;

  const AppThemeExtension.light()
      : cardBorder = AppColors.lightBorder,
        textMuted = AppColors.lightTextMuted,
        surface2 = AppColors.lightCard;

  @override
  AppThemeExtension copyWith({Color? cardBorder, Color? textMuted, Color? surface2}) {
    return AppThemeExtension(
      cardBorder: cardBorder ?? this.cardBorder,
      textMuted: textMuted ?? this.textMuted,
      surface2: surface2 ?? this.surface2,
    );
  }

  @override
  AppThemeExtension lerp(AppThemeExtension? other, double t) {
    if (other is! AppThemeExtension) return this;
    return AppThemeExtension(
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      surface2: Color.lerp(surface2, other.surface2, t)!,
    );
  }
}
