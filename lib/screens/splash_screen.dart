import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../routes/app_routes.dart';
import '../services/storage_service.dart';
import '../widgets/primary_button.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  final _storageService = StorageService();
  bool _hasSeenOnboarding = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );
    _controller.forward();
    _checkFirstLaunch();
  }

  Future<void> _checkFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    final hasSeenOnboarding = prefs.getBool("hasSeenOnboarding") ?? false;

    setState(() {
      _hasSeenOnboarding = hasSeenOnboarding;
      print("hasSeenOnboarding: $hasSeenOnboarding");
    });

    if (hasSeenOnboarding) {
      // Si ce n'est pas le premier lancement, attendre 3 secondes puis naviguer
      Future.delayed(const Duration(seconds: 3), () {
        _navigateToNextScreen();
      });
    }
  }

  Future<void> _navigateToNextScreen() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (!mounted) return;

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      Navigator.of(context).pushReplacementNamed('/locationpermissionscreen');
    } else {
      final prefs = await SharedPreferences.getInstance();

      if (!_hasSeenOnboarding) {
        // Si c'est le premier lancement, marquer comme vu
        await prefs.setBool("hasSeenOnboarding", true);
        Navigator.of(context).pushReplacementNamed(AppRoutes.onboarding);
      } else {
        final token = await _storageService.getToken();
        if (token == null) {
          await _storageService.deleteToken();
          Navigator.of(context).pushReplacementNamed(AppRoutes.signin);
        } else {
          Navigator.of(context).pushReplacementNamed(AppRoutes.homescreen);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFD700),
      body: Center(
        child: FadeTransition(
          opacity: _animation,
          child: Stack(
            children: [
              Image.asset(
                'assets/images/splashimg.jpg',
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
              ),
              Container(
                color: const Color(0xFFFFD700).withOpacity(0.5),
              ),
              Positioned(
                top: 300,
                left: 0,
                right: 0,
                child: Center(
                  child: Image.asset(
                    'assets/images/logoturbo.png',
                    width: 150,
                    height: 150,
                  ),
                ),
              ),
              // Afficher le bouton uniquement si c'est le premier lancement
              if (!_hasSeenOnboarding)
                Positioned(
                  bottom: 40,
                  left: 20,
                  right: 20,
                  child: PrimaryButton(
                    width: 157,
                    text: "Continuer",
                    onPressed: _navigateToNextScreen,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
