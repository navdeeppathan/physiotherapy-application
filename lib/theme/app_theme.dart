import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// MedPro Design System
/// Aesthetic: "Soft Medical Luxury" — organic curves, deep teal-azure, glassmorphism
/// Every color, radius, and shadow is intentional.
class AppColors {
  // ── Primary Palette ───────────────────────────────────────
  static const Color tealDeep    = Color(0xFF0D47A1); // Dark Blue
  // static const Color tealMid     = Color(0xFF1976D2); // Mid Blue
  static const Color tealLight   = Color(0xFF4FC3F7); // Light Blue
  static const Color azureDeep   = Color(0xFF1565C0);
  // static const Color azureMid    = Color(0xFF1976D2);
  static const Color azureLight  = Color(0xFF42A5F5);


// Keep existing, but soften these:
  static const azureMid = Color(0xFF378ADD);
  static const tealMid = Color(0xFF1D9E75);
  static const success = Color(0xFF639922);
  static const error = Color(0xFFE24B4A);

  static const bgLight = Color(0xFFF7F6F1);
  static const cardLight = Color(0xFFFFFFFF);
  static const borderLight = Color(0xFFE5E3DB);

  static const bgDark = Color(0xFF1A1A18);
  static const cardDark = Color(0xFF2C2C2A);
  static const borderDark = Color(0xFF444441);
  // \\\\\\\\\\\\\\\\\\\\\

  static const Color mainColor  = Color.fromRGBO(41,135, 188, 1);



  // ── Semantic ──────────────────────────────────────────────
  // static const Color success     = Color(0xFF2ECC71);
  static const Color warning     = Color(0xFFF39C12);
  // static const Color error       = Color(0xFFE74C3C);
  static const Color info        = Color(0xFF3498DB);

  // ── Light Theme Surfaces ──────────────────────────────────
  // static const Color bgLight     = Color(0xFFF0F7FF);
  static const Color surfaceLight= Color(0xFFFFFFFF);
  // static const Color cardLight   = Color(0xFFFFFFFF);
  static const Color textPrimaryLight  = Color(0xFF0D1B2A);
  static const Color textSecLight      = Color(0xFF546E7A);
  // static const Color borderLight       = Color(0xFFE3EDF7);

  // ── Dark Theme Surfaces ───────────────────────────────────
  // static const Color bgDark      = Color(0xFF0A1628);
  static const Color surfaceDark = Color(0xFF0F2040);
  // static const Color cardDark    = Color(0xFF162A4A);
  static const Color textPrimaryDark   = Color(0xFFE8F4FD);
  static const Color textSecDark       = Color(0xFF7FAACC);
  // static const Color borderDark        = Color(0xFF1E3A5F);

  // ── Gradients ─────────────────────────────────────────────
  static const LinearGradient primaryGrad = LinearGradient(
    colors: [Color(0xFF0D47A1), Color(0xFF4FC3F7)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGrad = LinearGradient(
    colors: [Color(0xFF0D47A1), Color(0xFF1976D2), Color(0xFF4FC3F7)],
    stops: [0.0, 0.5, 1.0],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGrad = LinearGradient(
    colors: [Color(0xFF0D47A1), Color(0xFF4FC3F7)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient warmGrad = LinearGradient(
    colors: [Color(0xFF11998E), Color(0xFF38EF7D)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkHeroGrad = LinearGradient(
    colors: [Color(0xFF0A1628), Color(0xFF0D47A1)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppRadius {
  static const double xs   = 8;
  static const double sm   = 12;
  static const double md   = 16;
  static const double lg   = 20;
  static const double xl   = 24;
  static const double xxl  = 32;
  static const double full = 100;
}

class AppShadows {
  static List<BoxShadow> soft(Color color) => [
    BoxShadow(
      color: color.withOpacity(0.08),
      blurRadius: 20,
      spreadRadius: 0,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> medium(Color color) => [
    BoxShadow(
      color: color.withOpacity(0.15),
      blurRadius: 30,
      spreadRadius: -2,
      offset: const Offset(0, 12),
    ),
  ];

  static List<BoxShadow> glow(Color color) => [
    BoxShadow(
      color: color.withOpacity(0.35),
      blurRadius: 24,
      spreadRadius: 0,
      offset: const Offset(0, 4),
    ),
  ];
}

class AppTheme {
  // ─────────────────────────────────────────────────────────
  //  LIGHT THEME
  // ─────────────────────────────────────────────────────────
  static ThemeData get light {
    final base = _buildTextTheme(Colors.black);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF0D47A1), // Dark Blue
        primary: const Color(0xFF0D47A1),
        secondary: const Color(0xFF4FC3F7), // Light Blue
        tertiary: const Color(0xFF1976D2),
        surface: AppColors.surfaceLight,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: AppColors.bgLight,
      textTheme: base,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleTextStyle: base.titleLarge?.copyWith(
          color: AppColors.textPrimaryLight,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimaryLight),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppColors.cardLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),
      inputDecorationTheme: _inputTheme(isDark: false),
      elevatedButtonTheme: _elevatedBtnTheme(),
      textButtonTheme: _textBtnTheme(),
      outlinedButtonTheme: _outlinedBtnTheme(isDark: false),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.bgLight,
        selectedColor: const Color(0xFF0D47A1),
        labelStyle: base.bodySmall,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.borderLight,
        thickness: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.textPrimaryLight,
        contentTextStyle: base.bodyMedium?.copyWith(color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surfaceLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xxl),
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────
  //  DARK THEME
  // ─────────────────────────────────────────────────────────
  static ThemeData get dark {
    final base = _buildTextTheme(Colors.white);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF0D47A1),
        primary: const Color(0xFF4FC3F7), // Light Blue
        secondary: const Color(0xFF1976D2),
        surface: AppColors.surfaceDark,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: AppColors.bgDark,
      textTheme: base,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        titleTextStyle: base.titleLarge?.copyWith(
          color: AppColors.textPrimaryDark,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimaryDark),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppColors.cardDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),
      inputDecorationTheme: _inputTheme(isDark: true),
      elevatedButtonTheme: _elevatedBtnTheme(),
      textButtonTheme: _textBtnTheme(),
      outlinedButtonTheme: _outlinedBtnTheme(isDark: true),
      dividerTheme: const DividerThemeData(
        color: AppColors.borderDark,
        thickness: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.cardDark,
        contentTextStyle: base.bodyMedium?.copyWith(color: AppColors.textPrimaryDark),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surfaceDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xxl),
          ),
        ),
      ),
    );
  }

  // ── Private helpers ────────────────────────────────────────
  static TextTheme _buildTextTheme(Color baseColor) {
    return GoogleFonts.dmSansTextTheme().copyWith(
      displayLarge: GoogleFonts.dmSans(
        fontSize: 32, fontWeight: FontWeight.w800, color: baseColor,
      ),
      displayMedium: GoogleFonts.dmSans(
        fontSize: 26, fontWeight: FontWeight.w700, color: baseColor,
      ),
      headlineLarge: GoogleFonts.dmSans(
        fontSize: 22, fontWeight: FontWeight.w700, color: baseColor,
      ),
      headlineMedium: GoogleFonts.dmSans(
        fontSize: 18, fontWeight: FontWeight.w600, color: baseColor,
      ),
      titleLarge: GoogleFonts.dmSans(
        fontSize: 16, fontWeight: FontWeight.w700, color: baseColor,
      ),
      titleMedium: GoogleFonts.dmSans(
        fontSize: 14, fontWeight: FontWeight.w600, color: baseColor,
      ),
      bodyLarge: GoogleFonts.dmSans(
        fontSize: 15, fontWeight: FontWeight.w400, color: baseColor,
      ),
      bodyMedium: GoogleFonts.dmSans(
        fontSize: 13, fontWeight: FontWeight.w400, color: baseColor,
      ),
      bodySmall: GoogleFonts.dmSans(
        fontSize: 11, fontWeight: FontWeight.w400,
        color: baseColor.withOpacity(0.6),
      ),
      labelLarge: GoogleFonts.dmSans(
        fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 0.3,
      ),
    );
  }

  static InputDecorationTheme _inputTheme({required bool isDark}) {
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;
    final fill = isDark
        ? AppColors.surfaceDark.withOpacity(0.6)
        : AppColors.bgLight;
    return InputDecorationTheme(
      filled: true,
      fillColor: fill,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(color: border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(color: border, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: Color(0xFF1976D2), width: 2), // Azure Mid equivalent
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.error, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      hintStyle: GoogleFonts.dmSans(
        fontSize: 14,
        color: (isDark ? AppColors.textSecDark : AppColors.textSecLight),
      ),
      labelStyle: GoogleFonts.dmSans(
        fontSize: 13,
        color: (isDark ? AppColors.textSecDark : AppColors.textSecLight),
      ),
      floatingLabelStyle: GoogleFonts.dmSans(
        fontSize: 12,
        color: const Color(0xFF1976D2), // Azure Mid equivalent
        fontWeight: FontWeight.w600,
      ),
    );
  }

  static ElevatedButtonThemeData _elevatedBtnTheme() {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF0D47A1), // Dark Blue
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size(double.infinity, 54),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        textStyle: GoogleFonts.dmSans(
          fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: 0.3,
        ),
      ),
    );
  }

  static TextButtonThemeData _textBtnTheme() {
    return TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: const Color(0xFF1976D2), // Azure Mid equivalent
        textStyle: GoogleFonts.dmSans(
          fontSize: 14, fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  static OutlinedButtonThemeData _outlinedBtnTheme({required bool isDark}) {
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFF1976D2), // Azure Mid equivalent
        side: const BorderSide(color: Color(0xFF1976D2), width: 1.5),
        minimumSize: const Size(double.infinity, 54),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        textStyle: GoogleFonts.dmSans(
          fontSize: 15, fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
