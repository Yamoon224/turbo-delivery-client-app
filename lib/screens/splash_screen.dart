import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../routes/app_routes.dart';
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
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _navigateToNextScreen() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      Navigator.of(context).pushReplacementNamed('/locationpermissionscreen');
    } else {
      Navigator.of(context).pushReplacementNamed(AppRoutes.onboarding);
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
}
