import 'package:flutter/material.dart';

import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import 'gradient_text.dart';

class CustomLoadingOverlay extends StatelessWidget {
  const CustomLoadingOverlay({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 110,
      width: 300,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 45.0,
              width: 45.0,
              child: ShaderMask(
                shaderCallback: (Rect bounds) {
                  return AppColors.linearGradient.createShader(bounds);
                },
                child: const CircularProgressIndicator(
                  strokeWidth: 6,
                  valueColor:
                      AlwaysStoppedAnimation<Color>(AppColors.primaryOrange),
                ),
              ),
            ),
            const SizedBox(height: 10),
            GradientText(
              "Chargement...",
              style: AppTextStyles.body(color: AppColors.lightRed)
                  .copyWith(decoration: TextDecoration.none),
            ),
          ],
        ),
      ),
    );
  }
}
