import 'package:flutter/material.dart';

/// Application color palette featuring Orange, Red, White, and Dark tones.
class AppColors {
  AppColors._();

  // Brand Primary & Secondary
  static const Color primaryOrange = Color(0xFFFF6B00);
  static const Color primaryOrangeDark = Color(0xFFE05500);
  static const Color primaryOrangeLight = Color(0xFFFFEDE0);
  static const Color secondaryRed = Color(0xFFE23744);
  static const Color secondaryRedLight = Color(0xFFFDEBED);

  // Gradients
  static const LinearGradient brandGradient = LinearGradient(
    colors: [Color(0xFFFF6B00), Color(0xFFE23744)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkHeaderGradient = LinearGradient(
    colors: [Color(0xFF1C1E26), Color(0xFF121318)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // Light Palette
  static const Color lightBackground = Color(0xFFF8F9FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFEAECEF);
  static const Color lightTextPrimary = Color(0xFF181A20);
  static const Color lightTextSecondary = Color(0xFF686D76);
  static const Color lightTextMuted = Color(0xFF9CA3AF);

  // Dark Palette
  static const Color darkBackground = Color(0xFF101116);
  static const Color darkSurface = Color(0xFF181A22);
  static const Color darkCard = Color(0xFF20232D);
  static const Color darkBorder = Color(0xFF2E323F);
  static const Color darkTextPrimary = Color(0xFFF9FAFB);
  static const Color darkTextSecondary = Color(0xFFA7AEBE);
  static const Color darkTextMuted = Color(0xFF6E7485);

  // Semantic & Food Status
  static const Color vegGreen = Color(0xFF1BA672);
  static const Color nonVegRed = Color(0xFFE23744);
  static const Color ratingAmber = Color(0xFFF59E0B);
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFDC2626);
  static const Color info = Color(0xFF2563EB);
}
