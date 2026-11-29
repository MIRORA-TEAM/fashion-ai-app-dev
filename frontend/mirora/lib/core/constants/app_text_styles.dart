import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'app_dimensions.dart';

/// MIRORA Design System — Typography Tokens
/// Serif (display/branding): Cormorant Garamond
/// Sans (body/UI):           DM Sans
class AppTextStyles {
  AppTextStyles._();

  // ── Serif Display ─────────────────────────────────────────────────────────

  /// Large MIRORA logo wordmark — gold, letter-spaced
  static TextStyle get logoDisplay => GoogleFonts.cormorantGaramond(
    fontSize: AppDimensions.fontLogoDisplay,
    fontWeight: FontWeight.w700,
    color: AppColors.goldOnDark,
    letterSpacing: 6.0,
  );

  /// Serif logo on light backgrounds
  static TextStyle get logoDisplayGold => GoogleFonts.cormorantGaramond(
    fontSize: AppDimensions.fontLogoDisplay,
    fontWeight: FontWeight.w700,
    color: AppColors.gold,
    letterSpacing: 6.0,
  );

  /// "THE COLLECTION" — large centred heading on dark Explore screen
  static TextStyle get collectionHeading => GoogleFonts.cormorantGaramond(
    fontSize: AppDimensions.fontCollectionHeading,
    fontWeight: FontWeight.w700,
    color: AppColors.goldOnDark,
    letterSpacing: 8.0,
  );

  /// Italic tagline — "Your Style. Reimagined." / "Try. Style. Be You."
  static TextStyle get taglineItalic => GoogleFonts.cormorantGaramond(
    fontSize: 20.0,
    fontWeight: FontWeight.w400,
    fontStyle: FontStyle.italic,
    color: AppColors.textLight,
    letterSpacing: 0.5,
  );

  // ── Sans Headings ─────────────────────────────────────────────────────────

  /// "Create Your Account" / "Welcome Back" — largest screen heading
  static TextStyle get headlineLarge => GoogleFonts.dmSans(
    fontSize: AppDimensions.fontH1,
    fontWeight: FontWeight.w800,
    color: AppColors.textDark,
    height: 1.2,
  );

  /// Screen titles, section headers
  static TextStyle get headlineMedium => GoogleFonts.dmSans(
    fontSize: AppDimensions.fontH2,
    fontWeight: FontWeight.w700,
    color: AppColors.textDark,
  );

  static TextStyle get titleLarge => GoogleFonts.dmSans(
    fontSize: AppDimensions.fontH3,
    fontWeight: FontWeight.w600,
    color: AppColors.textDark,
  );

  static TextStyle get titleMedium => GoogleFonts.dmSans(
    fontSize: 16.0,
    fontWeight: FontWeight.w500,
    color: AppColors.textDark,
  );

  // ── Body ──────────────────────────────────────────────────────────────────

  static TextStyle get bodyMedium => GoogleFonts.dmSans(
    fontSize: AppDimensions.fontBody,
    fontWeight: FontWeight.w400,
    color: AppColors.textMedium,
    height: 1.5,
  );

  static TextStyle get bodySmall => GoogleFonts.dmSans(
    fontSize: AppDimensions.fontLabel,
    fontWeight: FontWeight.w400,
    color: AppColors.textMedium,
  );

  // ── Labels / Special ──────────────────────────────────────────────────────

  /// Gold label — "AI Virtual Fashion Studio", "See all", links
  static TextStyle get labelGold => GoogleFonts.dmSans(
    fontSize: AppDimensions.fontLabel,
    fontWeight: FontWeight.w600,
    color: AppColors.gold,
    letterSpacing: 1.0,
  );

  static TextStyle get labelSmall => GoogleFonts.dmSans(
    fontSize: AppDimensions.fontCaption,
    fontWeight: FontWeight.w400,
    color: AppColors.textMedium,
  );

  /// Button labels — white text for primary buttons
  static TextStyle get buttonText => GoogleFonts.dmSans(
    fontSize: 16.0,
    fontWeight: FontWeight.w600,
    color: AppColors.textLight,
    letterSpacing: 0.3,
  );

  /// Price text — gold, medium weight
  static TextStyle get priceText => GoogleFonts.dmSans(
    fontSize: AppDimensions.fontBody,
    fontWeight: FontWeight.w600,
    color: AppColors.gold,
  );

  /// Large price on Product Details screen
  static TextStyle get priceLarge => GoogleFonts.dmSans(
    fontSize: 20.0,
    fontWeight: FontWeight.w700,
    color: AppColors.gold,
  );

  // ── Light-background variants (dark text on beige) ────────────────────────
  static TextStyle get headlineLargeOnLight =>
      headlineLarge.copyWith(color: AppColors.textDark);

  // ── Dark-background variants (white text on dark) ─────────────────────────
  static TextStyle get headlineLargeOnDark =>
      headlineLarge.copyWith(color: AppColors.textLight);
  static TextStyle get headlineMediumOnDark =>
      headlineMedium.copyWith(color: AppColors.textLight);
  static TextStyle get titleLargeOnDark =>
      titleLarge.copyWith(color: AppColors.textLight);
  static TextStyle get bodyMediumOnDark =>
      bodyMedium.copyWith(color: AppColors.textLight.withValues(alpha: 0.75));

  // ── App-level TextTheme ───────────────────────────────────────────────────
  static TextTheme get textTheme => TextTheme(
    displayLarge: logoDisplay,
    displayMedium: collectionHeading,
    displaySmall: taglineItalic,
    headlineLarge: headlineLarge,
    headlineMedium: headlineMedium,
    titleLarge: titleLarge,
    titleMedium: titleMedium,
    bodyMedium: bodyMedium,
    bodySmall: bodySmall,
    labelSmall: labelSmall,
  );
}
