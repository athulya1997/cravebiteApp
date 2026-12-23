import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typography scale powered by Plus Jakarta Sans with safe fallbacks.
class AppTextStyles {
  AppTextStyles._();

  static TextTheme buildTextTheme(TextTheme base, Color primary, Color secondary) {
    final jakarta = GoogleFonts.plusJakartaSansTextTheme(base);
    return jakarta.copyWith(
      displaySmall: jakarta.displaySmall?.copyWith(
        fontWeight: FontWeight.w800,
        color: primary,
        letterSpacing: -0.5,
      ),
      headlineMedium: jakarta.headlineMedium?.copyWith(
        fontWeight: FontWeight.w700,
        color: primary,
        letterSpacing: -0.3,
      ),
      headlineSmall: jakarta.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        color: primary,
      ),
      titleLarge: jakarta.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        fontSize: 19,
        color: primary,
      ),
      titleMedium: jakarta.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        fontSize: 16,
        color: primary,
      ),
      titleSmall: jakarta.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
        fontSize: 14,
        color: primary,
      ),
      bodyLarge: jakarta.bodyLarge?.copyWith(
        fontSize: 15,
        color: primary,
      ),
      bodyMedium: jakarta.bodyMedium?.copyWith(
        fontSize: 13.5,
        color: secondary,
      ),
      bodySmall: jakarta.bodySmall?.copyWith(
        fontSize: 12,
        color: secondary,
      ),
      labelLarge: jakarta.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
        fontSize: 14,
      ),
    );
  }
}
