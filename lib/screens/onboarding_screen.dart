import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../routes/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/gradient_text.dart';
import '../widgets/primary_button.dart';

class OnboardingScreen extends StatefulWidget {
  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const String ONBOARDING_KEY = 'has_seen_onboarding';

  List<OnboardingPage> pages = [
    OnboardingPage(
      image: 'assets/images/onb1.png',
      title: 'Commandez chez votre favori\nmagasins ou vendeurs',
      buttonText: 'Suivant',
    ),
    OnboardingPage(
      image: 'assets/images/onb2.png',
      title: 'Choisissez parmi une large\ngamme de plats délicieux',
      buttonText: 'Suivant',
    ),
    OnboardingPage(
      image: 'assets/images/onb3.png',
      title: 'Profitez d\'une livraison et d\'un\npaiement instantanés',
      buttonText: 'Commencer',
    ),
  ];

  void _goToLastPage() {
    _pageController.animateToPage(
      pages.length - 1,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("hasSeenOnboarding", true);

    if (!mounted) return;
    Navigator.pushReplacementNamed(context, AppRoutes.signin);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.7,
              child: PageView.builder(
                controller: _pageController,
                itemCount: pages.length,
                onPageChanged: (int page) {
                  setState(() {
                    _currentPage = page;
                  });
                },
                itemBuilder: (context, index) {
                  return pages[index];
                },
              ),
            ),
            SizedBox(
              //height: MediaQuery.of(context).size.height * 0.1,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      pages.length,
                      (index) => buildDot(index: index),
                    ),
                  ),
                  SizedBox(height: 20), // Espace entre les points et le bouton
                  PrimaryButton(
                    text: _currentPage == pages.length - 1
                        ? 'Commencer'
                        : 'Suivant',
                    width: 154,
                    height: 50,
                    onPressed: () {
                      if (_currentPage < pages.length - 1) {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      } else {
                        _completeOnboarding();
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildDot({required int index}) {
    return Container(
      height: 7,
      width: 7,
      margin: const EdgeInsets.only(right: 5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: _currentPage >= index ? AppColors.linearGradient : null,
        color: _currentPage >= index
            ? AppColors.primaryRed
            : Colors.grey.withOpacity(0.5),
      ),
    );
  }
}

class OnboardingPage extends StatelessWidget {
  final String image;
  final String title;
  final String buttonText;

  OnboardingPage({
    required this.image,
    required this.title,
    required this.buttonText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
          child: GradientText(
            title,
            style: AppTextStyles.body(size: "text2", fontWeight: "bold"),
          ),
        ),
        SizedBox(
          height: MediaQuery.of(context).size.width * 0.8,
          width: MediaQuery.of(context).size.width * 0.8,
          child: Image.asset(
            image,
            fit: BoxFit.cover,
          ),
        ),
      ],
    );
  }
}
