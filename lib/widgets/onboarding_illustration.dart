import 'package:flutter/material.dart';
import '../theme/app_colors_screen.dart';
import '../theme/app_theme.dart';

import '../screens/sign_in_screen.dart';

class OnboardingIllustration extends StatelessWidget {
  final IconData mainIcon;
  final List<IconData> satelliteIcons;

  const OnboardingIllustration({
    super.key,
    required this.mainIcon,
    required this.satelliteIcons,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220,
      width: 280,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            height: 150,
            width: 150,
            decoration: BoxDecoration(
              color: AppColors.sage.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(mainIcon, size: 78, color: AppColors.charcoal),
          ),
          Positioned(
            top: 18,
            right: 28,
            child: _SatelliteIcon(icon: satelliteIcons[0]),
          ),
          Positioned(
            bottom: 18,
            left: 28,
            child: _SatelliteIcon(icon: satelliteIcons[1]),
          ),
        ],
      ),
    );
  }
}

class _SatelliteIcon extends StatelessWidget {
  final IconData icon;

  const _SatelliteIcon({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: AppColors.sage, size: 28),
    );
  }
}

class OnboardingPageData {
  final IconData mainIcon;
  final List<IconData> satelliteIcons;
  final String title;
  final String description;

  const OnboardingPageData({
    required this.mainIcon,
    required this.satelliteIcons,
    required this.title,
    required this.description,
  });
}

const List<OnboardingPageData> _pages = [
  OnboardingPageData(
    mainIcon: Icons.home_work_outlined,
    satelliteIcons: [Icons.camera_alt_outlined, Icons.park_outlined],
    title: 'Analyse ton terrain\nen une photo',
    description:
        'Prends une photo de ton site : l\'app détecte l\'orientation, '
        'la végétation, la pente et les bâtiments voisins pour toi.',
  ),
  OnboardingPageData(
    mainIcon: Icons.wb_sunny_outlined,
    satelliteIcons: [Icons.air, Icons.water_drop_outlined],
    title: 'Des conseils climat\n100% locaux',
    description:
        'Entre ta localisation et reçois 3 à 5 conseils concrets : pluie, '
        'vents dominants, chaleur, nature du sol.',
  ),
  OnboardingPageData(
    mainIcon: Icons.lightbulb_outline,
    satelliteIcons: [Icons.architecture_outlined, Icons.eco_outlined],
    title: 'Des idées de projets\nadaptées à TON site',
    description:
        'Maison, extension, abri de jardin ou espace public : reçois 3 '
        'idées pensées spécialement pour ton terrain.',
  ),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _index = 0;

  bool get _isLast => _index == _pages.length - 1;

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
      MaterialPageRoute(builder: (_) => const SignInScreen()),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Column(
          children: [
            // Skip
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 20, top: 8),
                child: TextButton(
                  onPressed: _isLast ? null : _finish,
                  child: Text(
                    _isLast ? '' : 'Passer',
                    style: const TextStyle(
                      color: AppColors.charcoal,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) {
                  final page = _pages[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        OnboardingIllustration(
                          mainIcon: page.mainIcon,
                          satelliteIcons: page.satelliteIcons,
                        ),
                        const SizedBox(height: 40),
                        Text(
                          page.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: AppColors.charcoal,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          page.description,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15,
                            color: AppColors.charcoal.withOpacity(0.72),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            // Dark bottom panel — echoes the reference splash screen
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(28, 28, 28, 32),
              decoration: const BoxDecoration(
                color: AppColors.charcoal,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(32),
                  topRight: Radius.circular(32),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _pages.length,
                      (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 8,
                        width: i == _index ? 24 : 8,
                        decoration: BoxDecoration(
                          color: i == _index
                              ? AppColors.sage
                              : Colors.white.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _next,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.charcoal,
                      ),
                      child: Text(_isLast ? 'Commencer' : 'Suivant'),
                    ),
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