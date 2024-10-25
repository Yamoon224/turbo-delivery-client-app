import 'package:flutter/material.dart';

import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';

class PrimaryButton extends StatelessWidget {
  final String text;
  final IconData? icon;
  final void Function()? onPressed;
  final double? width;
  final double? height;
  final Gradient? gradient;
  final bool isDisabled;
  final String? fontSize;

  const PrimaryButton({
    super.key,
    required this.text,
    this.icon,
    this.onPressed,
    this.width,
    this.height = 50,
    this.gradient,
    this.isDisabled = false,
    this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            elevation: 0,
            padding: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            side: const BorderSide(color: Colors.transparent),
          ),
          onPressed: isDisabled
              ? null
              : onPressed, // Désactiver le bouton si isDisabled est vrai
          child: Ink(
            width: width,
            height: height,
            decoration: BoxDecoration(
              gradient: gradient ?? AppColors.linearGradient,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  icon != null
                      ? Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: Icon(icon, color: AppColors.white),
                        )
                      : const SizedBox(),
                  Text(
                    text,
                    style: AppTextStyles.body(
                      color: AppColors.white,
                      size: fontSize ?? 'text6',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (isDisabled)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.5),
                borderRadius: BorderRadius.circular(15),
              ),
            ),
          ),
      ],
    );
  }
}
