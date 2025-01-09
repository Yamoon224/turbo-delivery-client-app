import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:turbodeliveryclient/widgets/gradient_text.dart';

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
    // if (status.isGranted) {
    if (!status.isGranted) {
      await showDialog(
          context: context,
          builder: (context) {
            return Dialog(
                insetPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                child: SingleChildScrollView(
                  child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 16),
                      child: Column(
                        children: [
                          GradientText("Informations",
                              style: AppTextStyles.body(
                                  size: 'text4', fontWeight: 'bold')),
                          const SizedBox(height: 16),
                          Text(
                            "Certaines fonctionnalités, comme les restaurants proches de vous, ne sont pas disponibles sans la localisation.Vous pouvez modifier cette autorisation à tout moment dans les paramètres.",
                            textAlign: TextAlign.center,
                            style: AppTextStyles.body(),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              PrimaryButton(
                                text: "Ok",
                                width: 100,
                                onPressed: () {
                                  Navigator.of(context).pop(true);
                                },
                              )
                            ],
                          )
                        ],
                      )),
                ));
          });
    }
    Navigator.of(context).pop(true);
    // Navigator.of(context).pushReplacementNamed(AppRoutes.onboarding);
    // }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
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
                text: 'Continuer',
              ),
              const SizedBox(height: 30),
              Text(
                'Activer votre localisation pour vous aider à trouver les meilleurs restaurants. Vous pouvez modifier cette autorisation à tout moment dans les paramètres',
                //"Pour utiliser les données, l'application a besoin",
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
