import 'package:flutter/material.dart';

/// MIRORA Design System — Color Tokens
/// Extracted from Figma: AI-powered virtual fashion app (zTgv4kSsFHqsZ8fLMafVky)
class AppColors {
  AppColors._();

  // ── Backgrounds ──────────────────────────────────────────────────────────
  /// Pure near-black — Onboarding screens, Explore catalogue
  static const Color darkBg = Color(0xFF0D0D0D);

  /// Warm beige — Auth screens, Home, Profile, Product Details, Offline
  static const Color beige = Color(0xFFF0E6D3);

  // ── Cards / Surfaces ─────────────────────────────────────────────────────
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFF1A1A1A);
  static const Color chipUnselected = Color(0xFFE8DCC8);
  static const Color divider = Color(0xFFD4C4A8);

  // ── Gold / Primary Accent ────────────────────────────────────────────────
  /// Primary gold — CTA buttons, selected chips, active nav tab, icons
  static const Color gold = Color(0xFF8B6914);

  /// Lighter gold — "See all" links, "Forgot Password?", anchor text
  static const Color goldLight = Color(0xFFA07820);

  /// Gold on dark bg — "THE COLLECTION" heading, prices on Explore
  static const Color goldOnDark = Color(0xFFC9972A);

  /// Gold button background (GET STARTED, Sign Up, Log in)
  static const Color goldButton = Color(0xFF7A5C12);

  // ── Text ─────────────────────────────────────────────────────────────────
  static const Color textDark = Color(0xFF1C1208);
  static const Color textMedium = Color(0xFF5C4A2A);
  static const Color textLight = Color(0xFFFFFFFF);
  static const Color textHint = Color(0xFFA89880);

  // ── Functional ───────────────────────────────────────────────────────────
  static const Color error = Color(0xFFB00020);
  static const Color success = Color(0xFF2E7D32);

  // ── Gradients ────────────────────────────────────────────────────────────
  static const LinearGradient darkToGold = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF0D0D0D), Color(0xFF2A1A04)],
  );

  static const LinearGradient goldenFabric = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFB8870A), Color(0xFF6B4C08), Color(0xFFC9972A)],
  );

  static const LinearGradient darkOverlay = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Colors.transparent, Color(0xCC000000)],
  );
}
