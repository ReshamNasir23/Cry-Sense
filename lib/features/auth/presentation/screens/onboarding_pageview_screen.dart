import 'package:cry_sense/core/constants/app_colors.dart';
import 'package:cry_sense/core/constants/app_images.dart';
import 'package:cry_sense/core/routes/app_routes.dart';
import 'package:cry_sense/shared/widgets/app_button.dart';
import 'package:flutter/material.dart';

class OnboardingPageViewScreen extends StatefulWidget {
  const OnboardingPageViewScreen({super.key});

  @override
  State<OnboardingPageViewScreen> createState() => _OnboardingPageViewScreenState();
}

class _OnboardingPageViewScreenState extends State<OnboardingPageViewScreen> {
  late PageController _pageController;
  int _currentPage = 0;

  final List<_OnboardingPage> _pages = [
    _OnboardingPage(
      image: AppImages.onboarding1Image,
      title: 'Understand Your Baby Better',
      subtitle: 'Translation of your daddy\'s needs through AI-powered sound analysis. Calmness starts here.',
    ),
    _OnboardingPage(
      image: AppImages.onboarding2Image,
      title: 'Record Baby Cry Easily',
      subtitle: 'Hold the microphone near your little one. Our AI analyzes the sound patterns to understand their hidden needs in seconds.',
    ),
    _OnboardingPage(
      image: AppImages.onboarding3Image,
      title: 'Get Instant Need Prediction',
      subtitle: 'Our AI decodes your baby\'s cries in seconds, identifying hunger, fatigue, or discomfort with soothing accuracy.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToNextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _navigateToNextScreen();
    }
  }

  void _navigateToNextScreen() {
    Navigator.pushNamed(context, AppRoutes.babyProfileCreation);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: PageView.builder(
          controller: _pageController,
          onPageChanged: (index) {
            setState(() {
              _currentPage = index;
            });
          },
          itemCount: _pages.length,
          itemBuilder: (context, index) {
            final page = _pages[index];
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 22),
                    // Image section
                    SizedBox(
                      height: 300,
                      child: Image.asset(
                        page.image,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 40),
                    // Title
                    Text(
                      page.title,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: scheme.onSurface,
                          ),
                    ),
                    const SizedBox(height: 16),
                    // Subtitle
                    Text(
                      page.subtitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                            height: 1.6,
                          ),
                    ),
                    const SizedBox(height: 30),
                    // Page indicator dots
                    Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          _pages.length,
                          (dotIndex) => AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: _currentPage == dotIndex ? 24 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(999),
                              color: _currentPage == dotIndex
                                  ? AppColors.primary
                                  : AppColors.primary.withValues(alpha: 0.3),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    // Button
                    AppButton(
                      text: _currentPage == _pages.length - 1 ? 'Start Now' : 'Next',
                      icon: _currentPage == _pages.length - 1
                          ? Icons.check_circle_rounded
                          : Icons.arrow_forward_rounded,
                      onPressed: _goToNextPage,
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _OnboardingPage {
  final String image;
  final String title;
  final String subtitle;

  _OnboardingPage({
    required this.image,
    required this.title,
    required this.subtitle,
  });
}
