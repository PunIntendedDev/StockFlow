// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Meridian Slate — professional teal & slate commerce palette.
class AppColors {
  AppColors._();

  // ─── Brand Teal ──────────────────────────────────────────────
  static const teal700 = Color(0xFF0F766E);
  static const teal600 = Color(0xFF0D9488);
  static const teal500 = Color(0xFF14B8A6);
  static const teal400 = Color(0xFF2DD4BF);
  static const teal100 = Color(0xFFCCFBF1);
  static const teal50  = Color(0xFFF0FDFA);

  // ─── Accent Coral & Gold ─────────────────────────────────────
  static const coral600 = Color(0xFFE11D48);
  static const coral500 = Color(0xFFF43F5E);
  static const coral50  = Color(0xFFFFF1F2);

  static const gold600 = Color(0xFFD97706);
  static const gold500 = Color(0xFFF59E0B);
  static const gold400 = Color(0xFFFBBF24);
  static const gold50  = Color(0xFFFFFBEB);

  // ─── Slate Neutrals ──────────────────────────────────────────
  static const slate900 = Color(0xFF0F172A);
  static const slate800 = Color(0xFF1E293B);
  static const slate700 = Color(0xFF334155);
  static const slate600 = Color(0xFF475569);
  static const slate500 = Color(0xFF64748B);
  static const slate400 = Color(0xFF94A3B8);
  static const slate200 = Color(0xFFE2E8F0);
  static const slate100 = Color(0xFFF1F5F9);
  static const slate50  = Color(0xFFF8FAFC);

  // ─── Semantic aliases (backward compat) ──────────────────────
  static const indigo600 = teal600;
  static const indigo500 = teal500;
  static const indigo400 = teal400;
  static const indigo100 = teal100;
  static const indigo50  = teal50;

  static const violet600 = Color(0xFF7C3AED);
  static const violet500 = Color(0xFF8B5CF6);

  static const emerald600 = teal700;
  static const emerald500 = teal500;
  static const emerald400 = teal400;
  static const emerald50  = teal50;

  static const amber500 = gold500;
  static const amber400 = gold400;
  static const amber50  = gold50;

  static const red500 = coral500;
  static const red400 = coral500;
  static const red50  = coral50;

  // ─── Light Mode ───────────────────────────────────────────────
  static const lightBg       = Color(0xFFF4F7FA);
  static const lightSurface  = Color(0xFFFFFFFF);
  static const lightCard     = Color(0xFFFFFFFF);
  static const lightBorder   = Color(0xFFE2E8F0);
  static const lightTextPrimary   = slate900;
  static const lightTextSecondary = slate500;

  // ─── Dark Mode ────────────────────────────────────────────────
  static const darkBg       = Color(0xFF060D17);
  static const darkSurface  = Color(0xFF0C1524);
  static const darkCard     = Color(0xFF131F30);
  static const darkCardAlt  = Color(0xFF0F1929);
  static const darkBorder   = Color(0xFF243044);
  static const darkTextPrimary   = Color(0xFFF1F5F9);
  static const darkTextSecondary = Color(0xFF94A3B8);
}

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme => _buildTheme(Brightness.light);
  static ThemeData get darkTheme  => _buildTheme(Brightness.dark);

  static TextTheme _textTheme(Brightness brightness, Color textPrimary, Color textSecondary) {
    final base = GoogleFonts.plusJakartaSansTextTheme(
      brightness == Brightness.dark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
    );
    return base.copyWith(
      displayLarge: GoogleFonts.plusJakartaSans(fontSize: 36, fontWeight: FontWeight.w800, color: textPrimary, letterSpacing: -1.5),
      displayMedium: GoogleFonts.plusJakartaSans(fontSize: 28, fontWeight: FontWeight.w700, color: textPrimary, letterSpacing: -1),
      headlineLarge: GoogleFonts.plusJakartaSans(fontSize: 24, fontWeight: FontWeight.w700, color: textPrimary, letterSpacing: -0.5),
      headlineMedium: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.w600, color: textPrimary),
      headlineSmall: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w600, color: textPrimary),
      titleLarge: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w700, color: textPrimary),
      titleMedium: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600, color: textPrimary),
      titleSmall: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary),
      bodyLarge: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w400, color: textPrimary),
      bodyMedium: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w400, color: textSecondary),
      bodySmall: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w400, color: textSecondary),
      labelLarge: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600, color: textPrimary),
      labelMedium: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w500, color: textSecondary),
      labelSmall: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w500, color: textSecondary),
    );
  }

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    final primary   = isDark ? AppColors.teal400 : AppColors.teal600;
    final secondary = isDark ? AppColors.gold400 : AppColors.gold600;
    final bg        = isDark ? AppColors.darkBg      : AppColors.lightBg;
    final surface   = isDark ? AppColors.darkSurface  : AppColors.lightSurface;
    final cardColor = isDark ? AppColors.darkCard     : AppColors.lightCard;
    final textPrimary   = isDark ? AppColors.darkTextPrimary   : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final borderColor   = isDark ? AppColors.darkBorder        : AppColors.lightBorder;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: Colors.white,
      primaryContainer: isDark ? AppColors.teal600.withOpacity(0.22) : AppColors.teal50,
      onPrimaryContainer: isDark ? AppColors.teal400 : AppColors.teal700,
      secondary: secondary,
      onSecondary: Colors.white,
      secondaryContainer: isDark ? AppColors.gold600.withOpacity(0.2) : AppColors.gold50,
      onSecondaryContainer: isDark ? AppColors.gold400 : AppColors.gold600,
      tertiary: AppColors.violet500,
      onTertiary: Colors.white,
      tertiaryContainer: isDark ? AppColors.violet500.withOpacity(0.2) : const Color(0xFFEDE9FE),
      onTertiaryContainer: AppColors.violet500,
      error: isDark ? AppColors.coral500 : AppColors.coral600,
      onError: Colors.white,
      errorContainer: isDark ? AppColors.coral500.withOpacity(0.18) : AppColors.coral50,
      onErrorContainer: isDark ? AppColors.coral500 : AppColors.coral600,
      surface: surface,
      onSurface: textPrimary,
      surfaceContainerHighest: cardColor,
      onSurfaceVariant: textSecondary,
      outline: borderColor,
      outlineVariant: borderColor.withOpacity(0.5),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: textPrimary,
      onInverseSurface: surface,
      inversePrimary: isDark ? AppColors.teal600 : AppColors.teal400,
    );

    final font = GoogleFonts.plusJakartaSans;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: bg,

      textTheme: _textTheme(brightness, textPrimary, textSecondary),

      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: bg,
        foregroundColor: textPrimary,
        centerTitle: false,
        titleTextStyle: font(fontSize: 20, fontWeight: FontWeight.w700, color: textPrimary, letterSpacing: -0.3),
        iconTheme: IconThemeData(color: textPrimary),
      ),

      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: borderColor.withOpacity(0.8), width: 1),
        ),
        margin: EdgeInsets.zero,
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          textStyle: font(fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: 0.1),
        ).copyWith(
          overlayColor: WidgetStateProperty.all(Colors.white.withOpacity(0.08)),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          side: BorderSide(color: primary.withOpacity(0.6), width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          textStyle: font(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: font(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AppColors.darkCardAlt : AppColors.slate50,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: borderColor)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: borderColor)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: primary, width: 2)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: colorScheme.error)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: colorScheme.error, width: 2)),
        labelStyle: font(fontSize: 14, color: textSecondary, fontWeight: FontWeight.w500),
        hintStyle: font(fontSize: 14, color: textSecondary.withOpacity(0.55)),
        prefixIconColor: textSecondary,
        suffixIconColor: textSecondary,
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: cardColor,
        selectedColor: isDark ? primary.withOpacity(0.22) : AppColors.teal50,
        labelStyle: font(fontSize: 13, fontWeight: FontWeight.w500),
        side: BorderSide(color: borderColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      ),

      dividerTheme: DividerThemeData(color: borderColor, thickness: 1, space: 1),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? AppColors.darkCard : AppColors.slate900,
        contentTextStyle: font(fontSize: 14, color: Colors.white, fontWeight: FontWeight.w500),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        behavior: SnackBarBehavior.floating,
        elevation: 8,
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.white : textSecondary),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? primary : borderColor),
      ),

      popupMenuTheme: PopupMenuThemeData(
        color: cardColor,
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: font(fontSize: 14, fontWeight: FontWeight.w500, color: textPrimary),
      ),
    );
  }

  // ─── Gradient Helpers ─────────────────────────────────────────
  static LinearGradient get primaryGradient => const LinearGradient(
    colors: [AppColors.teal700, AppColors.teal500],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient get accentGradient => const LinearGradient(
    colors: [AppColors.teal600, Color(0xFF0891B2)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient get successGradient => const LinearGradient(
    colors: [AppColors.teal700, AppColors.teal500],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient get warmGradient => const LinearGradient(
    colors: [AppColors.gold600, AppColors.gold400],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient cardSurfaceGradient(bool isDark) => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: isDark
        ? [AppColors.darkCard, AppColors.darkCardAlt]
        : [Colors.white, AppColors.slate50],
  );

  static LinearGradient scaffoldGradient(bool isDark) => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: isDark
        ? [AppColors.darkSurface, AppColors.darkBg]
        : [const Color(0xFFFAFCFE), AppColors.lightBg],
  );

  // ─── Shadow Helpers ───────────────────────────────────────────
  static List<BoxShadow> get cardShadow => [
    BoxShadow(color: AppColors.slate900.withOpacity(0.06), blurRadius: 20, offset: const Offset(0, 6)),
    BoxShadow(color: AppColors.slate900.withOpacity(0.03), blurRadius: 6, offset: const Offset(0, 2)),
  ];

  static List<BoxShadow> cardShadowColored(Color color) => [
    BoxShadow(color: color.withOpacity(0.18), blurRadius: 24, offset: const Offset(0, 8)),
    BoxShadow(color: AppColors.slate900.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2)),
  ];

  static List<BoxShadow> get floatingShadow => [
    BoxShadow(color: AppColors.slate900.withOpacity(0.16), blurRadius: 32, offset: const Offset(0, 12)),
    BoxShadow(color: AppColors.slate900.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 3)),
  ];

  static List<BoxShadow> get inputShadow => [
    BoxShadow(color: AppColors.slate900.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2)),
  ];

  static List<BoxShadow> primaryGlow(Color color) => [
    BoxShadow(color: color.withOpacity(0.4), blurRadius: 22, offset: const Offset(0, 6)),
    BoxShadow(color: color.withOpacity(0.15), blurRadius: 8, offset: const Offset(0, 2)),
  ];
}
