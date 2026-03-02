import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../../../config/routes/route_names.dart';
import '../../../../config/themes/app_colors.dart';
import '../../../../core/widgets/custom_button.dart';

/// 3-slide onboarding with asymmetrical layouts and smooth transitions
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  final _slides = const [
    _OnboardingSlide(
      icon: Iconsax.chart_success,
      title: 'Track\nEverything',
      description:
          'Habits, expenses, fitness, mood,\nsleep — all in one beautiful app.',
      accent: AppColors.primary,
    ),
    _OnboardingSlide(
      icon: Iconsax.trend_up,
      title: 'See Your\nProgress',
      description:
          'Beautiful charts and insights that\nmake data feel personal.',
      accent: AppColors.secondary,
    ),
    _OnboardingSlide(
      icon: Iconsax.medal_star,
      title: 'Build Better\nHabits',
      description:
          'Streaks, badges, and gentle reminders\nto keep you on track.',
      accent: AppColors.success,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      body: Stack(
        children: [
          // Page view
          PageView.builder(
            controller: _pageController,
            itemCount: _slides.length,
            onPageChanged: (i) => setState(() => _currentPage = i),
            itemBuilder: (context, index) {
              final slide = _slides[index];
              return _buildSlide(context, slide, isDark);
            },
          ),
          // Bottom section
          Positioned(
            left: 0,
            right: 0,
            bottom: bottomPadding + 40,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                children: [
                  SmoothPageIndicator(
                    controller: _pageController,
                    count: _slides.length,
                    effect: ExpandingDotsEffect(
                      dotWidth: 8,
                      dotHeight: 8,
                      expansionFactor: 3,
                      spacing: 6,
                      activeDotColor: AppColors.primary,
                      dotColor: isDark ? AppColors.grey700 : AppColors.grey300,
                    ),
                  ),
                  const SizedBox(height: 40),
                  if (_currentPage == _slides.length - 1) ...[
                    PrimaryButton(
                      text: 'Get Started',
                      onPressed: () => context.go(RouteNames.loginPath),
                    ),
                    const SizedBox(height: 12),
                    SecondaryButton(
                      text: 'I already have an account',
                      onPressed: () => context.go(RouteNames.loginPath),
                    ),
                  ] else
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: () => context.go(RouteNames.loginPath),
                          child: Text(
                            'Skip',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.lightTextSecondary,
                            ),
                          ),
                        ),
                        PrimaryButton(
                          text: 'Next',
                          isExpanded: false,
                          onPressed: () => _pageController.nextPage(
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.easeOutCubic,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlide(
    BuildContext context,
    _OnboardingSlide slide,
    bool isDark,
  ) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Spacer(flex: 2),
            // Icon container — asymmetrical placement
            Align(
              alignment: Alignment.centerLeft,
              child:
                  Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          color: slide.accent.withValues(
                            alpha: isDark ? 0.15 : 0.1,
                          ),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: slide.accent.withValues(alpha: 0.12),
                          ),
                        ),
                        child: Icon(slide.icon, size: 40, color: slide.accent),
                      )
                      .animate()
                      .fadeIn(duration: 500.ms, delay: 200.ms)
                      .slideX(
                        begin: -0.2,
                        end: 0,
                        duration: 600.ms,
                        delay: 200.ms,
                        curve: Curves.easeOutCubic,
                      ),
            ),
            const SizedBox(height: 40),
            // Title — large, editorial
            Text(
                  slide.title,
                  style: GoogleFonts.poppins(
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                    height: 1.1,
                    letterSpacing: -1.5,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                  ),
                )
                .animate()
                .fadeIn(duration: 500.ms, delay: 350.ms)
                .slideY(begin: 0.15, end: 0, duration: 500.ms, delay: 350.ms),
            const SizedBox(height: 18),
            // Description
            Text(
                  slide.description,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                    height: 1.6,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                )
                .animate()
                .fadeIn(duration: 500.ms, delay: 500.ms)
                .slideY(begin: 0.15, end: 0, duration: 500.ms, delay: 500.ms),
            const Spacer(flex: 3),
          ],
        ),
      ),
    );
  }
}

class _OnboardingSlide {
  final IconData icon;
  final String title;
  final String description;
  final Color accent;

  const _OnboardingSlide({
    required this.icon,
    required this.title,
    required this.description,
    required this.accent,
  });
}
