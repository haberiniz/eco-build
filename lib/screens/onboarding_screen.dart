
import 'package:flutter/material.dart';

import '../theme/app_colors_screen.dart';
import 'sign_in_screen.dart';
import '../generated/l10n/app_localizations.dart';

/// One onboarding page = one full-bleed photo + title/description.
class OnboardingPageData {
  final String imagePath;
  final String title;
  final String description;

  const OnboardingPageData({
    required this.imagePath,
    required this.title,
    required this.description,
  });
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() =>
      _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();

  int _index = 0;

  static const int _pageCount = 3;

  bool get _isLast => _index == _pageCount - 1;

  void _next() {
    if (_isLast) {
      _finish();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _finish() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => const SignInScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // Localized onboarding content
    final List<OnboardingPageData> pages = [
      OnboardingPageData(
        imagePath: 'assets/pexels-lucianasena-1860627.jpg',
        title: l10n.onboardingTitle1,
        description: l10n.onboardingDesc1,
      ),
      OnboardingPageData(
        imagePath:
            'assets/pexels-aysegul-aytoren-46790226-16111002.jpg',
        title: l10n.onboardingTitle2,
        description: l10n.onboardingDesc2,
      ),
      OnboardingPageData(
        imagePath:
            'assets/pexels-aysegul-aytoren-46790226-15756766.jpg',
        title: l10n.onboardingTitle3,
        description: l10n.onboardingDesc3,
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.charcoal,
      body: PageView.builder(
        controller: _controller,
        itemCount: pages.length,
        onPageChanged: (i) {
          setState(() => _index = i);
        },
        itemBuilder: (context, i) {
          return _OnboardingPage(
            data: pages[i],
            isFirst: i == 0,
            isLast: i == pages.length - 1,
            currentIndex: _index,
            pageCount: pages.length,
            onNext: _next,
            onSkip: _finish,
          );
        },
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  final OnboardingPageData data;
  final bool isFirst;
  final bool isLast;
  final int currentIndex;
  final int pageCount;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  const _OnboardingPage({
    required this.data,
    required this.isFirst,
    required this.isLast,
    required this.currentIndex,
    required this.pageCount,
    required this.onNext,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Background image
        Image.asset(
          data.imagePath,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: AppColors.sage,
            alignment: Alignment.center,
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                '${l10n.imageMissing}\n${data.imagePath}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.charcoal,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),

        // Dark gradient overlay
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.charcoal.withOpacity(0.0),
                AppColors.charcoal.withOpacity(0.15),
                AppColors.charcoal.withOpacity(0.92),
              ],
              stops: const [0.0, 0.45, 0.85],
            ),
          ),
        ),

        SafeArea(
          child: Column(
            children: [
              // Top bar
              Padding(
                padding:
                    const EdgeInsetsDirectional.fromSTEB(
                  24, 12, 16, 0,
                ),
                child: Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(width: 64),

                    if (!isLast)
                      TextButton(
                        onPressed: onSkip,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.cream,
                        ),
                        child: Text(
                          l10n.skip,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    else
                      const SizedBox(width: 64),
                  ],
                ),
              ),

              const Spacer(),

              // Bottom content
              Padding(
                padding:
                    const EdgeInsetsDirectional.fromSTEB(
                  28, 0, 28, 32,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.title,
                      textAlign: TextAlign.start,
                      style: const TextStyle(
                        color: AppColors.cream,
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      data.description,
                      textAlign: TextAlign.start,
                      style: TextStyle(
                        color: AppColors.cream.withOpacity(0.85),
                        fontSize: 14.5,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Page indicator
                    Row(
                      children: List.generate(
                        pageCount,
                        (i) => AnimatedContainer(
                          duration:
                              const Duration(milliseconds: 250),
                          margin:
                              const EdgeInsetsDirectional.only(
                            end: 6,
                          ),
                          height: 6,
                          width:
                              i == currentIndex ? 22 : 6,
                          decoration: BoxDecoration(
                            color: i == currentIndex
                                ? AppColors.sage
                                : AppColors.cream
                                    .withOpacity(0.35),
                            borderRadius:
                                BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Next / Start button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: onNext,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.cream,
                          foregroundColor:
                              AppColors.charcoal,
                          minimumSize:
                              const Size.fromHeight(56),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(28),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          isLast ? l10n.start : l10n.next,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
