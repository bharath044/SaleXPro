import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ── Executive Precision Design System ────────────────────────────
// Primary:  #000666 (Deep Navy)
// Gradient: #1a237e → #343d96
// Accent:   #8690ee (Soft Indigo)
// Surface:  #f9f9f9 → layered whites
// Success:  #48ab4d
// Error:    #ba1a1a

class AppColors {
  // ── Primary ─────────────────────────────────────────────────────
  static const Color primary          = Color(0xFF000666); // Deep navy
  static const Color primaryLight     = Color(0xFF1A237E); // Gradient end
  static const Color primaryLighter   = Color(0xFF343D96); // Hover/container
  static const Color primaryAccent    = Color(0xFF8690EE); // Light indigo accent
  static const Color primaryFixed     = Color(0xFFE0E0FF); // Very light indigo tint

  // ── Surface Layers (no-border rule) ─────────────────────────────
  static const Color background       = Color(0xFFF9F9F9); // base
  static const Color surfaceLow       = Color(0xFFF3F3F3); // cards on bg
  static const Color surface          = Color(0xFFEEEEEE); // containers
  static const Color surfaceHigh      = Color(0xFFE8E8E8); // inputs filled
  static const Color surfaceHighest   = Color(0xFFE2E2E2); // highest layer
  static const Color white            = Color(0xFFFFFFFF); // floating cards

  // ── Text ────────────────────────────────────────────────────────
  static const Color textPrimary      = Color(0xFF1A1C1C); // on-surface
  static const Color textSecondary    = Color(0xFF454652); // on-surface-variant
  static const Color textMuted        = Color(0xFF767683); // outline/muted

  // ── Semantic ────────────────────────────────────────────────────
  static const Color success          = Color(0xFF48AB4D); // tertiary green
  static const Color successContainer = Color(0xFF00390A);
  static const Color warning          = Color(0xFFF39C12); // orange accent
  static const Color error            = Color(0xFFBA1A1A);
  static const Color errorContainer   = Color(0xFFFFDAD6);
  static const Color info             = Color(0xFF4C56AF); // surface-tint blue

  // ── Legacy aliases (keeps old code working) ─────────────────────
  static const Color accentOrange     = Color(0xFFF39C12);
  static const Color divider          = Color(0xFFE2E2E2);
  static const Color secondary        = Color(0xFFF3F3F3);
  static const Color accent           = Color(0xFF48AB4D);
}

class AppTheme {
  static ThemeData get lightTheme {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme(
        brightness: Brightness.light,
        primary:          AppColors.primary,
        onPrimary:        Colors.white,
        primaryContainer: AppColors.primaryLight,
        onPrimaryContainer: AppColors.primaryAccent,
        secondary:        const Color(0xFF5E5E5F),
        onSecondary:      Colors.white,
        secondaryContainer: const Color(0xFFE0DFDF),
        onSecondaryContainer: const Color(0xFF626363),
        tertiary:         AppColors.success,
        onTertiary:       Colors.white,
        tertiaryContainer: AppColors.successContainer,
        onTertiaryContainer: AppColors.success,
        error:            AppColors.error,
        onError:          Colors.white,
        errorContainer:   AppColors.errorContainer,
        onErrorContainer: const Color(0xFF93000A),
        surface:          AppColors.background,
        onSurface:        AppColors.textPrimary,
        surfaceContainerHighest: AppColors.surfaceHighest,
        outline:          AppColors.textMuted,
        outlineVariant:   const Color(0xFFC6C5D4),
      ),
      scaffoldBackgroundColor: AppColors.background,
    );

    return base.copyWith(
      // ── Typography ──────────────────────────────────────────────
      textTheme: GoogleFonts.manropeTextTheme(base.textTheme).copyWith(
        // Headlines — Manrope
        displayLarge:  GoogleFonts.manrope(
            fontSize: 56, fontWeight: FontWeight.w800, color: AppColors.textPrimary, letterSpacing: -1.0),
        displayMedium: GoogleFonts.manrope(
            fontSize: 44, fontWeight: FontWeight.w800, color: AppColors.textPrimary, letterSpacing: -0.5),
        headlineLarge: GoogleFonts.manrope(
            fontSize: 32, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        headlineMedium: GoogleFonts.manrope(
            fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        headlineSmall: GoogleFonts.manrope(
            fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        titleLarge:    GoogleFonts.manrope(
            fontSize: 22, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
        titleMedium:   GoogleFonts.manrope(
            fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
        titleSmall:    GoogleFonts.manrope(
            fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
        // Body / Labels — Inter
        bodyLarge:     GoogleFonts.inter(
            fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.textPrimary),
        bodyMedium:    GoogleFonts.inter(
            fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textPrimary),
        bodySmall:     GoogleFonts.inter(
            fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.textSecondary),
        labelLarge:    GoogleFonts.inter(
            fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
        labelMedium:   GoogleFonts.inter(
            fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
        labelSmall:    GoogleFonts.inter(
            fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.textMuted),
      ),

      // ── AppBar ──────────────────────────────────────────────────
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.manrope(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      // ── Cards ───────────────────────────────────────────────────
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24), // xl — 24px
        ),
        margin: EdgeInsets.zero,
      ),

      // ── Elevated Buttons ─────────────────────────────────────────
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 52),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9999), // pill / full
          ),
          textStyle: GoogleFonts.manrope(
            fontSize: 15, fontWeight: FontWeight.w700,
          ),
        ),
      ),

      // ── Outlined Buttons ─────────────────────────────────────────
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: BorderSide.none,
          backgroundColor: AppColors.surfaceHighest,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9999),
          ),
          textStyle: GoogleFonts.manrope(
            fontSize: 14, fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // ── Input Fields — Filled, no outline ────────────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceHigh,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.error, width: 1),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        labelStyle: GoogleFonts.inter(
            fontSize: 14, color: AppColors.textSecondary),
        hintStyle: GoogleFonts.inter(
            fontSize: 14, color: AppColors.textMuted),
      ),

      // ── Chips ────────────────────────────────────────────────────
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surfaceLow,
        selectedColor: AppColors.primaryFixed,
        labelStyle: GoogleFonts.inter(
            fontSize: 12, fontWeight: FontWeight.w500),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(9999),
        ),
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),

      // ── Bottom Nav ────────────────────────────────────────────────
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.white,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textMuted,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
      ),

      // ── Divider ──────────────────────────────────────────────────
      dividerTheme: const DividerThemeData(
        color: AppColors.surfaceHighest,
        thickness: 1,
        space: 0,
      ),
    );
  }
}

// ── Gradient Helpers ─────────────────────────────────────────────
class AppGradients {
  /// Primary hero gradient: deep navy → indigo (135°)
  static const LinearGradient primary = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF000666), Color(0xFF1A237E)],
  );

  /// Lighter variation for cards/chips
  static const LinearGradient soft = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1A237E), Color(0xFF343D96)],
  );

  /// Success green gradient
  static const LinearGradient success = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2E7D32), Color(0xFF48AB4D)],
  );
}

// ── Shadow Helpers ────────────────────────────────────────────────
class AppShadows {
  /// Ambient card shadow — diffused, never pure black
  static List<BoxShadow> get card => [
    BoxShadow(
      color: const Color(0xFF1A1C1C).withOpacity(0.06),
      offset: const Offset(0, 8),
      blurRadius: 24,
      spreadRadius: 0,
    ),
  ];

  static List<BoxShadow> get fab => [
    BoxShadow(
      color: const Color(0xFF000666).withOpacity(0.25),
      offset: const Offset(0, 8),
      blurRadius: 24,
      spreadRadius: 0,
    ),
  ];
}
