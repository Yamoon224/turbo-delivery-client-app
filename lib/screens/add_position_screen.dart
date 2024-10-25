import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import '../routes/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/gradient_text.dart';
import '../widgets/primary_button.dart';

class AddPositionScreen extends StatefulWidget {
  const AddPositionScreen({super.key});

  @override
  State<AddPositionScreen> createState() => _AddPositionScreenState();
}

class _AddPositionScreenState extends State<AddPositionScreen> {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: const Text('Définir la position'),
          ),
          body: Scaffold(
            body: Stack(
              children: [
                // Image qui s'étend sur tout l'écran
                Image.asset(
                  'assets/images/map.png', // Remplacez par le chemin de votre image
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                ),

                Positioned(
                  left: 213,
                  top: 128,
                  child: Column(
                    children: [
                      ShaderMask(
                        shaderCallback: (Rect bounds) {
                          return const LinearGradient(
                            colors: [Color(0xFF00D685), Color(0xFF3BB346)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ).createShader(bounds);
                        },
                        child: const Icon(
                          TablerIcons.map_pin_filled,
                          size: 25,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        height: 66,
                        width: 144,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.mediumGrey.withOpacity(0.2),
                              offset: const Offset(0, 2),
                              blurRadius: 2,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Marcory Zone 4, Rue du Canal',
                              style: AppTextStyles.body(fontWeight: 'bold'),
                              textAlign: TextAlign.center,
                            ),
                            GradientText(
                              'Utiliser ce point',
                              style: AppTextStyles.body(size: 'text7'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppColors.white,
            ),
            child: PrimaryButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              text: 'Continuer',
            ),
          ),
        ),
      ],
    );
  }
}
