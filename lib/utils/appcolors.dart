import 'package:flutter/material.dart';

class AppColors {
  // Couleurs principales
  static const Color primaryRed = Color(0xFFFF0000);
  static const Color primaryOrange = Color(0xFFFF4500);

  // Nuances de rouge
  static const Color darkRed = Color(0xFF8B0000);
  static const Color lightRed = Color(0xFFFF6666);

  // Nuances d'orange
  static const Color darkOrange = Color(0xFFFF8C00);
  static const Color lightOrange = Color(0xFFFFB347);

  // Nuances de rose
  static const Color darkPink = Color(0xFFFF1493);
  static const Color lightPink = Color(0xFFFFB6C1);

  // Couleurs neutres
  static const Color black = Color(0xFF000000);
  static const Color white = Color(0xFFFFFFFF);

  // Nuances de gris
  static const Color darkGrey = Color(0xFF333333);
  static const Color mediumGrey = Color(0xFF6B6E82);
  static const Color lightGrey = Color(0xFFD3D3D3);

  static const LinearGradient linearGradient = LinearGradient(
    colors: [Color(0xFFD61355), Color(0xFFFF0000)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Color textFieldColor = Color(0xFFF0F5FA);

  // Nouvelles couleurs ajoutées
  static const Color lightGreen = Color(0xFF3BB346);
  static const Color darkGreen = Color(0xFF2E7D32);
}
