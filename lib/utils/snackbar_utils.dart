import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';

class SnackBarUtils {
  static void showCustomSnackBar({
    required BuildContext context,
    required String message,
    IconData? icon,
    Duration duration = const Duration(seconds: 3),
    Color backgroundColor = Colors.black,
    bool showIcon = true,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        animation: CurvedAnimation(
          parent: const AlwaysStoppedAnimation(1),
          curve: Curves.elasticOut,
        ),
        duration: duration,
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        behavior: SnackBarBehavior.floating,
        elevation: 2,
        backgroundColor: backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        content: Row(
          children: [
            if (showIcon) ...[
              Icon(
                icon ?? TablerIcons.alert_circle,
                color: AppColors.white,
              ),
              const SizedBox(width: 20),
            ],
            Expanded(
              child: Text(
                message,
                style: AppTextStyles.body(color: AppColors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Méthodes pratiques pour différents types de SnackBars
  static void showError({
    required BuildContext context,
    required String message,
  }) {
    showCustomSnackBar(
      context: context,
      message: message,
      icon: TablerIcons.alert_circle,
      backgroundColor: Colors.red,
    );
  }

  static void showSuccess({
    required BuildContext context,
    required String message,
  }) {
    showCustomSnackBar(
      context: context,
      message: message,
      icon: TablerIcons.circle_check,
      backgroundColor: Colors.green,
    );
  }

  static void showInfo({
    required BuildContext context,
    required String message,
  }) {
    showCustomSnackBar(
      context: context,
      message: message,
      icon: TablerIcons.info_circle,
      backgroundColor: Colors.blue,
    );
  }

  static void showWarning({
    required BuildContext context,
    required String message,
  }) {
    showCustomSnackBar(
      context: context,
      message: message,
      icon: TablerIcons.alert_triangle,
      backgroundColor: Colors.orange,
    );
  }
}
