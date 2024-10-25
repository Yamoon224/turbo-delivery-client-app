import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../routes/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../widgets/primary_button.dart';

class LocationPermissionScreen extends StatefulWidget {
  const LocationPermissionScreen({super.key});

  @override
  State<LocationPermissionScreen> createState() =>
      _LocationPermissionScreenState();
}

class _LocationPermissionScreenState extends State<LocationPermissionScreen> {
  Future<void> _requestLocationPermission() async {
    final status = await Permission.location.request();
    print(status);
    if (status.isGranted) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.onboarding);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Spacer(),
              Image.asset(
                'assets/images/locationpic.png',
                width: 160,
                height: 220,
                fit: BoxFit.cover,
              ),
              const SizedBox(height: 80),
              PrimaryButton(
                onPressed: _requestLocationPermission,
                text: 'Activer la localisation',
              ),
              const SizedBox(height: 30),
              Text(
                "Pour utiliser les données, l'application a besoin",
                style: AppTextStyles.body(),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 170),
            ],
          ),
        ),
      ),
    );
  }
}
