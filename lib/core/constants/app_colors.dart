import 'package:flutter/material.dart';

/// Aspiron Design System Colors - Kerala PSC Health Inspector Ed-Tech
class AppColors {
  AppColors._();

  // Primary Medical & Emerald Brand Colors
  static const Color primaryDark = Color(0xFF0F766E);      // Deep Teal/Emerald
  static const Color primary = Color(0xFF0D9488);          // Vibrant Emerald
  static const Color primaryLight = Color(0xFF14B8A6);     // Mint Teal
  static const Color primaryAccent = Color(0xFF0F766E);    // Rich Teal Accent (high contrast on light)
  static const Color primaryContainer = Color(0xFFCCFBF1); // Soft Mint Container
  static const Color secondary = Color(0xFF0284C7);        // Uplifting Sky Blue
  static const Color secondaryLight = Color(0xFF0EA5E9);   // Bright Sky Blue

  // Pleasant Light Mode Surface & Backgrounds
  static const Color backgroundDark = Color(0xFFF4FAF8);   // Soft Mint-Ivory Canvas
  static const Color surfaceDark = Color(0xFFFFFFFF);      // Crisp Pure White Card
  static const Color surfaceElevated = Color(0xFFEEF6F4);  // Soft Seafoam Surface
  static const Color surfaceHighlight = Color(0xFFE0F2FE); // Gentle Sky Highlight
  static const Color borderDark = Color(0xFFD9E8E4);       // Subtle Sage-Slate Border

  // Light Mode Colors
  static const Color backgroundLight = Color(0xFFF4FAF8);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color borderLight = Color(0xFFD9E8E4);

  // Status & Feedback Colors
  static const Color success = Color(0xFF059669);          // Positive Emerald Green
  static const Color successContainer = Color(0xFFD1FAE5);
  static const Color warning = Color(0xFFD97706);          // Warm Sunny Amber
  static const Color warningContainer = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFDC2626);            // Clear Crimson Red
  static const Color errorContainer = Color(0xFFFEE2E2);
  static const Color info = Color(0xFF0284C7);             // Info Sky Blue

  // PSC Special Badge & Rank Colors
  static const Color pscGold = Color(0xFFD97706);          // Warm Amber Gold (readable on light)
  static const Color pscNegativeMark = Color(0xFFE11D48);  // Negative Marking Rose

  // Text Colors
  static const Color textPrimary = Color(0xFF0F172A);      // Deep Slate Ink
  static const Color textSecondary = Color(0xFF475569);    // Balanced Slate
  static const Color textMuted = Color(0xFF64748B);        // Soft Muted Slate
  static const Color textWhite = Color(0xFFFFFFFF);        // Pure White (for colored buttons/banners)

  // Security Overlay Colors
  static const Color securityBlackout = Color(0xFF030712);
  static const Color watermarkText = Color(0x38FFFFFF);    // ~20% Opacity
}
