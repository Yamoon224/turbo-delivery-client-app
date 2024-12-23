import 'package:flutter/material.dart';

import 'appcolors.dart';

class AppTextStyles {
  static TextStyle title({
    String fontWeight = "bold",
    Color color = AppColors.black,
    String size = 'display5',
    bool fullWidth = false,
  }) {
    return TextStyle(
      fontWeight: _getFontWeight(fontWeight),
      letterSpacing: -0.5,
      color: color,
      fontSize: _getTitleFontSize(size),
      decoration: TextDecoration.none,
    );
  }

  static TextStyle subtitle({
    Color color = AppColors.black,
    bool fullWidth = true,
  }) {
    return TextStyle(
      fontSize: 18,
      color: color,
      height: 1.5,
    );
  }

  static TextStyle body({
    Color color = AppColors.black,
    String size = 'text6',
    String fontWeight = 'regular',
  }) {
    return TextStyle(
        fontSize: _getBodyFontSize(size),
        color: color,
        height: 1.25,
        fontWeight: _getFontWeight(fontWeight));
  }

  // static double _getFontSize(String size) {
  //   switch (size) {
  //     case 'display1':
  //       return 48;
  //     case 'display2':
  //       return 40;
  //     case 'display3':
  //       return 36;
  //     case 'display4':
  //       return 32;
  //     case 'display5':
  //       return 28;
  //     case 'text1':
  //       return 24;
  //     case 'text2':
  //       return 20;
  //     case 'text3':
  //       return 18;
  //     case 'text4':
  //       return 16;
  //     case 'text5':
  //       return 14;
  //     case 'text6':
  //       return 12;
  //     case 'text7':
  //       return 10;
  //     default:
  //       return 10;
  //   }
  // }

  static double _getBodyFontSize(String size) {
    switch (size) {
      case 'text1':
        return 24;
      case 'text2':
        return 20;
      case 'text3':
        return 18;
      case 'text4':
        return 16;
      case 'text5':
        return 14;
      case 'text6':
        return 13;
      case 'text7':
        return 10;
      default:
        return 10;
    }
  }

  static double _getTitleFontSize(String size) {
    switch (size) {
      case 'display1':
        return 48;
      case 'display2':
        return 40;
      case 'display3':
        return 36;
      case 'display4':
        return 32;
      case 'display5':
        return 28;
      default:
        return 28;
    }
  }

  static FontWeight _getFontWeight(String fontWeight) {
    switch (fontWeight) {
      case 'bold':
        return FontWeight.bold;
      case 'semibold':
        return FontWeight.w500;
      case 'medium':
        return FontWeight.w300;
      case 'regular':
        return FontWeight.normal;
      default:
        return FontWeight.bold;
    }
  }
}
