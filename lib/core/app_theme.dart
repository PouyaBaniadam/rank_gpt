import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color backgroundColor = Color(0xFF0F111D);
  static const Color cardColor = Color(0xFF181B2C);
  static const Color cardBorderColor = Color(0xFF282C45);
  static const Color primaryAccent = Color(0xFF6366F1);
  static const Color emeraldAccent = Color(0xFF10B981);
  static const Color textPrimary = Color(0xFFF3F4F6);
  static const Color textSecondary = Color(0xFF9CA3AF);

  static ThemeData get softDarkTheme {
    final baseTheme = ThemeData.dark();

    return baseTheme.copyWith(
      scaffoldBackgroundColor: backgroundColor,
      primaryColor: primaryAccent,
      cardColor: cardColor,
      colorScheme: const ColorScheme.dark(
        primary: primaryAccent,
        secondary: emeraldAccent,
        surface: cardColor,
      ),
      textTheme: GoogleFonts.ubuntuTextTheme(baseTheme.textTheme).copyWith(
        bodyLarge: const TextStyle(color: textPrimary, fontSize: 15),
        bodyMedium: const TextStyle(color: textSecondary, fontSize: 13),
        titleLarge: const TextStyle(color: textPrimary, fontWeight: FontWeight.bold, fontSize: 20),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardColor,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: cardBorderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: cardBorderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primaryAccent, width: 1.5),
        ),
      ),
    );
  }

  static Widget buildBlurCard({required Widget child, double blur = 4.0, double opacity = 0.15}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          decoration: BoxDecoration(
            color: cardColor.withValues(alpha: opacity),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cardBorderColor.withValues(alpha: 0.15), width: 1),
          ),
          child: child,
        ),
      ),
    );
  }
}
