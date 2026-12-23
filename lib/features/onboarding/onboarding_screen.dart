import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/routes/app_router.dart';
import '../../core/services/storage_service.dart';
import '../../core/widgets/app_button.dart';

class _OnboardingSlide {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colors;

  const _OnboardingSlide({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colors,
  });
}

/// 4-slide interactive onboarding introducing CraveBite's core experience.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _pageIndex = 0;

  static const _slides = [
    _OnboardingSlide(
      title: 'Welcome to CraveBite',
      subtitle:
          'Experience restaurant-quality meals delivered hot and fresh right to your doorstep.',
      icon: Icons.restaurant_menu_rounded,
      colors: [Color(0xFFFF6B00), Color(0xFFE23744)],
    ),
    _OnboardingSlide(
      title: 'Discover Nearby Kitchens',
      subtitle:
          'Browse top-rated neighborhood spots, curated cloud kitchens, and exclusive local offers.',
      icon: Icons.explore_rounded,
      colors: [Color(0xFFE23744), Color(0xFFFF8533)],
    ),
    _OnboardingSlide(
      title: 'Order Your Favorite Food',
      subtitle:
          'Customize portions, pick extra toppings, apply instant coupons, and save your go-to dishes.',
      icon: Icons.lunch_dining_rounded,
      colors: [Color(0xFFFF6B00), Color(0xFFD97706)],
    ),
    _OnboardingSlide(
      title: 'Fast & Live Delivery',
      subtitle:
          'Track your rider on the map in real time from kitchen prep until it reaches your door.',
      icon: Icons.delivery_dining_rounded,
      colors: [Color(0xFF1F2937), Color(0xFFFF6B00)],
    ),
  ];

  Future<void> _finishTo(String route) async {
    await StorageService.setBool(AppConstants.keyOnboardingSeen, true);
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, route);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _pageIndex == _slides.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => _finishTo(AppRoutes.login),
                child: const Text(
                  'Skip',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _pageIndex = i),
                itemBuilder: (_, i) {
                  final slide = _slides[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 210,
                          height: 210,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: slide.colors,
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(56),
                            boxShadow: [
                              BoxShadow(
                                color: slide.colors.first.withValues(alpha: 0.3),
                                blurRadius: 28,
                                offset: const Offset(0, 14),
                              ),
                            ],
                          ),
                          child: Icon(
                            slide.icon,
                            size: 96,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 40),
                        Text(
                          slide.title,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          slide.subtitle,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.color,
                                height: 1.5,
                              ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_slides.length, (i) {
                final active = i == _pageIndex;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  height: 8,
                  width: active ? 26 : 8,
                  decoration: BoxDecoration(
                    color: active
                        ? AppColors.primaryOrange
                        : AppColors.lightBorder,
                    borderRadius: BorderRadius.circular(8),
                  ),
                );
              }),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              child: Column(
                children: [
                  AppButton(
                    label: isLast ? 'Login to Continue' : 'Next',
                    onPressed: () {
                      if (isLast) {
                        _finishTo(AppRoutes.login);
                      } else {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOut,
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _finishTo(AppRoutes.register),
                          child: const Text('Create Account'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextButton(
                          onPressed: () => _finishTo(AppRoutes.main),
                          child: const Text('Explore Menu'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
