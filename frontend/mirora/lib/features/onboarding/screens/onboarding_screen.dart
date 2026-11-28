import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../shared/widgets/mirora_button.dart';

/// 3-page onboarding carousel matching the Figma design.
/// Dark background, serif branding, golden accents, page indicator.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _onGetStarted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_onboarding', true);
    if (!mounted) return;
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: Stack(
        children: [
          // ── Page Content ───────────────────────────────────────────────
          // ScrollConfiguration lets the mouse / trackpad drag pages on
          // Windows desktop (by default only touch can drag a PageView).
          ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(
              dragDevices: {
                PointerDeviceKind.touch,
                PointerDeviceKind.mouse,
                PointerDeviceKind.trackpad,
              },
            ),
            child: PageView(
              controller: _pageController,
              onPageChanged: (i) => setState(() => _currentPage = i),
              children: [
                _Page1(),
                const _Page2(),
                _Page3(onGetStarted: _onGetStarted),
              ],
            ),
          ),

          // ── Dots Indicator (all pages) ─────────────────────────────────
          Positioned(
            bottom: 32,
            left: 0,
            right: 0,
            child: Center(
              child: SmoothPageIndicator(
                controller: _pageController,
                count: 3,
                // Clicking a dot jumps to that page
                onDotClicked: (i) => _pageController.animateToPage(
                  i,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                ),
                effect: ExpandingDotsEffect(
                  activeDotColor: AppColors.goldOnDark,
                  dotColor: Colors.white.withValues(alpha: 0.3),
                  dotHeight: 7,
                  dotWidth: 7,
                  expansionFactor: 3.5,
                  spacing: 6,
                ),
              ),
            ),
          ),

          // ── Skip button (pages 1 & 2) ──────────────────────────────────
          if (_currentPage < 2)
            Positioned(
              top: 0,
              right: 0,
              child: SafeArea(
                child: TextButton(
                  onPressed: _onGetStarted,
                  child: Text(
                    'Skip',
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.5),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Page 1: Logo + Tagline ────────────────────────────────────────────────────

class _Page1 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.onboardingPagePadding,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(flex: 2),

          // Stylised M logo
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFE8C46A), Color(0xFF8B6914)],
            ).createShader(bounds),
            child: Text(
              'M',
              style: GoogleFonts.cormorantGaramond(
                fontSize: 120,
                fontWeight: FontWeight.w300,
                color: Colors.white,
                letterSpacing: -8,
                height: 0.85,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // MIRORA wordmark
          Text(
            'MIRORA',
            style: GoogleFonts.cormorantGaramond(
              fontSize: 38,
              fontWeight: FontWeight.w700,
              color: AppColors.goldOnDark,
              letterSpacing: 8.0,
            ),
          ),
          const SizedBox(height: 10),

          // Subtitle
          Text(
            'AI-POWERED VIRTUAL\nFASHION STUDIO',
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(
              fontSize: 11,
              fontWeight: FontWeight.w400,
              color: Colors.white.withValues(alpha: 0.55),
              letterSpacing: 2.5,
              height: 1.8,
            ),
          ),
          const SizedBox(height: 20),

          // Gold divider
          Container(
            width: 40,
            height: 1.5,
            color: AppColors.goldOnDark.withValues(alpha: 0.6),
          ),
          const SizedBox(height: 20),

          // Italic tagline
          Text(
            'Your Style. Reimagined.',
            style: GoogleFonts.cormorantGaramond(
              fontSize: 22,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w400,
              color: AppColors.textLight.withValues(alpha: 0.85),
              letterSpacing: 0.5,
            ),
          ),

          const Spacer(flex: 3),
        ],
      ),
    );
  }
}

// ── Page 2: Full-bleed fashion image + text overlay ──────────────────────────

class _Page2 extends StatelessWidget {
  const _Page2();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Fashion photo background gradient
        Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0.2, -0.3),
              radius: 1.0,
              colors: [Color(0xFF3A2A18), Color(0xFF1A1208), Color(0xFF0D0D0D)],
            ),
          ),
        ),

        // Warm atmospheric overlay
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                AppColors.darkBg.withValues(alpha: 0.7),
                AppColors.darkBg,
              ],
              stops: const [0.3, 0.7, 1.0],
            ),
          ),
        ),

        // Text overlay at bottom
        Positioned(
          bottom: 80,
          left: AppDimensions.onboardingPagePadding,
          right: AppDimensions.onboardingPagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'MIRORA',
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textLight,
                  letterSpacing: 6,
                ),
              ),
              Text(
                'VIRTUAL FASHION STUDIO',
                style: GoogleFonts.dmSans(
                  fontSize: 11,
                  color: Colors.white.withValues(alpha: 0.6),
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 14),
              Container(width: 40, height: 1.5, color: AppColors.goldOnDark),
              const SizedBox(height: 14),
              Text(
                'Try. Style. Be You.',
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 22,
                  fontStyle: FontStyle.italic,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Page 3: Split layout — features + GET STARTED ────────────────────────────

class _Page3 extends StatelessWidget {
  const _Page3({required this.onGetStarted});

  final VoidCallback onGetStarted;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Golden fabric gradient on the right half
        Positioned(
          right: 0,
          top: 0,
          bottom: 0,
          width: size.width * 0.42,
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFB8870A),
                  Color(0xFFD4A820),
                  Color(0xFF6B4C08),
                  Color(0xFFC9972A),
                ],
                stops: [0.0, 0.3, 0.7, 1.0],
              ),
            ),
          ),
        ),

        // Dark overlay blending into the left
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          width: size.width * 0.65,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  AppColors.darkBg,
                  AppColors.darkBg.withValues(alpha: 0.85),
                ],
              ),
            ),
          ),
        ),

        // Content on the left
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(
              left: AppDimensions.onboardingPagePadding,
              right: AppDimensions.onboardingPagePadding,
              top: 20,
              bottom: 72,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // MIRORA small logo
                Text(
                  'MIRORA',
                  style: GoogleFonts.cormorantGaramond(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.goldOnDark,
                    letterSpacing: 4,
                  ),
                ),
                Text(
                  'EXPLORE. TRY. OWN.',
                  style: GoogleFonts.dmSans(
                    fontSize: 9,
                    color: Colors.white.withValues(alpha: 0.5),
                    letterSpacing: 2.5,
                  ),
                ),
                const Spacer(),

                // Main heading
                Text(
                  'AI Virtual Try-On\n& Personal Styling',
                  style: GoogleFonts.dmSans(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textLight,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 10),

                // Italic subtitle
                Text(
                  'See how every outfit looks on you,\nwith the power of AI.',
                  style: GoogleFonts.cormorantGaramond(
                    fontSize: 15,
                    fontStyle: FontStyle.italic,
                    color: Colors.white.withValues(alpha: 0.7),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),

                // Feature bullets
                ..._features.map(
                  (f) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _FeatureBullet(title: f.$1, subtitle: f.$2),
                  ),
                ),

                const Spacer(),

                // GET STARTED button
                SizedBox(
                  width: size.width * 0.55,
                  child: MiroraButton(
                    label: 'GET STARTED',
                    onPressed: onGetStarted,
                    hasArrow: true,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static const List<(String, String)> _features = [
    ('Virtual Try-On', 'See the perfect fit'),
    ('AI Stylist', 'Personalized recommendations'),
    ('Curated Looks', 'For every occasion'),
    ('Your Wardrobe', 'All in one'),
  ];
}

class _FeatureBullet extends StatelessWidget {
  const _FeatureBullet({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.goldOnDark.withValues(alpha: 0.5),
              width: 1,
            ),
          ),
          child: const Icon(Icons.add, size: 14, color: AppColors.goldOnDark),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.dmSans(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textLight,
              ),
            ),
            Text(
              subtitle,
              style: GoogleFonts.dmSans(
                fontSize: 11,
                color: Colors.white.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
