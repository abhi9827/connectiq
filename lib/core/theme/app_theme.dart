import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Brand Color Palette
  static const Color obsidianBg = Color(0xFF080B11);
  static const Color darkCanvas = Color(0xFF0D121D);
  static const Color darkCard = Color(0xFF131A29);
  static const Color darkCardHover = Color(0xFF1A2338);
  static const Color darkCardBorder = Color(0xFF212E48);
  
  static const Color primaryNeon = Color(0xFF6366F1); // Electric Indigo
  static const Color secondaryNeon = Color(0xFF0EA5E9); // Vivid Cyan
  static const Color accentViolet = Color(0xFF8B5CF6);
  static const Color accentEmerald = Color(0xFF10B981);
  static const Color accentAmber = Color(0xFFF59E0B);
  static const Color accentRose = Color(0xFFF43F5E);

  static const Color textHighEmphasis = Color(0xFFF8FAFC);
  static const Color textMediumEmphasis = Color(0xFF94A3B8);
  static const Color textLowEmphasis = Color(0xFF64748B);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: obsidianBg,
      colorScheme: const ColorScheme(
        brightness: Brightness.dark,
        primary: primaryNeon,
        onPrimary: Colors.white,
        primaryContainer: Color(0xFF282F4E),
        onPrimaryContainer: Color(0xFFC7D2FE),
        secondary: secondaryNeon,
        onSecondary: Colors.black,
        secondaryContainer: Color(0xFF13364B),
        onSecondaryContainer: Color(0xFFBAE6FD),
        tertiary: accentViolet,
        onTertiary: Colors.white,
        error: accentRose,
        onError: Colors.white,
        surface: darkCanvas,
        onSurface: textHighEmphasis,
        surfaceContainerLowest: obsidianBg,
        surfaceContainerLow: darkCanvas,
        surfaceContainer: darkCard,
        surfaceContainerHigh: darkCardHover,
        surfaceContainerHighest: Color(0xFF232D44),
        outline: darkCardBorder,
        outlineVariant: Color(0xFF192235),
      ),
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).copyWith(
        displayLarge: GoogleFonts.inter(
          color: textHighEmphasis,
          fontWeight: FontWeight.w800,
          letterSpacing: -1.5,
        ),
        displayMedium: GoogleFonts.inter(
          color: textHighEmphasis,
          fontWeight: FontWeight.w700,
          letterSpacing: -1.0,
        ),
        headlineLarge: GoogleFonts.inter(
          color: textHighEmphasis,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
        headlineMedium: GoogleFonts.inter(
          color: textHighEmphasis,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.5,
        ),
        titleLarge: GoogleFonts.inter(
          color: textHighEmphasis,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
        ),
        titleMedium: GoogleFonts.inter(
          color: textHighEmphasis,
          fontWeight: FontWeight.w500,
        ),
        bodyLarge: GoogleFonts.inter(
          color: textHighEmphasis,
          fontSize: 16,
          height: 1.5,
        ),
        bodyMedium: GoogleFonts.inter(
          color: textMediumEmphasis,
          fontSize: 14,
          height: 1.5,
        ),
        bodySmall: GoogleFonts.inter(
          color: textLowEmphasis,
          fontSize: 12,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: darkCanvas,
        foregroundColor: textHighEmphasis,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: darkCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: darkCardBorder, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: darkCardBorder,
        thickness: 1,
        space: 1,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: darkCard,
        disabledColor: darkCanvas,
        selectedColor: primaryNeon.withValues(alpha: 0.25),
        secondarySelectedColor: primaryNeon,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        labelStyle: GoogleFonts.inter(fontSize: 12, color: textHighEmphasis),
        secondaryLabelStyle: GoogleFonts.inter(fontSize: 12, color: Colors.white),
        brightness: Brightness.dark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: darkCardBorder, width: 0.8),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkCard,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        hintStyle: GoogleFonts.inter(color: textLowEmphasis, fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: darkCardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: darkCardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primaryNeon, width: 1.5),
        ),
      ),
    );
  }

  static ThemeData get lightTheme => darkTheme; // Enforce dark-first premium tech aesthetic
}
