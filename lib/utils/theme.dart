import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'appcolors.dart';

class AppTheme {
  static const Color lightPrimaryColor = Color.fromARGB(255, 255, 78, 47);
  static const Color darkPrimaryColor = Colors.indigo;
  static const Color secondaryColor = Color.fromARGB(255, 255, 217, 0);
  static const Color lightBackgroundColor = Colors.white;
  static const Color darkBackgroundColor = Color(0xFF121212);
  static const Color textColor = Color(0xFF333333);

  static ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    primaryColor: lightPrimaryColor,
    scaffoldBackgroundColor: lightBackgroundColor,
    colorScheme: const ColorScheme.light(
      // primary: AppColors.white,
      primary: lightPrimaryColor,
      secondary: secondaryColor,
      surface: lightBackgroundColor,
      onPrimary: Colors.white,
      onSecondary: Colors.black,

      onSurface: textColor,
    ),
    textTheme: GoogleFonts.poppinsTextTheme().apply(bodyColor: textColor),
    //textTheme: textTheme,
    appBarTheme: AppBarTheme(
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      color: Colors.transparent,
      centerTitle: true,
      elevation: 0,
      iconTheme: const IconThemeData(color: textColor),
      titleTextStyle: GoogleFonts.publicSans(
        //color: textColor,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        foreground: Paint()
          ..shader = AppColors.linearGradient
              .createShader(const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0)),
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppColors.lightGrey),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: lightPrimaryColor),
      ),
    ),
    buttonTheme: const ButtonThemeData(
      buttonColor: lightPrimaryColor,
      textTheme: ButtonTextTheme.primary,
    ),
  );

  static TextTheme textTheme = TextTheme(
    displayLarge:
        GoogleFonts.poppins(fontSize: 32, fontWeight: FontWeight.bold),
    displayMedium:
        GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold),
    displaySmall:
        GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold),
    headlineMedium:
        GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600),
    headlineSmall:
        GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600),
    titleLarge: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
    bodyLarge: GoogleFonts.poppins(fontSize: 16),
    bodyMedium: GoogleFonts.poppins(fontSize: 14),
    bodySmall: GoogleFonts.poppins(fontSize: 12),
  );

  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    primaryColor: darkPrimaryColor,
    scaffoldBackgroundColor: darkBackgroundColor,
    colorScheme: ColorScheme.dark(
      primary: darkPrimaryColor,
      secondary: secondaryColor,
      background: darkBackgroundColor,
      surface: Color(0xFF1E1E1E),
      onPrimary: Colors.white,
      onSecondary: Colors.black,
      onBackground: Colors.white,
      onSurface: Colors.white,
    ),
    textTheme: GoogleFonts.poppinsTextTheme().apply(bodyColor: Colors.white),
    appBarTheme: const AppBarTheme(
      color: lightPrimaryColor,
      elevation: 0,
    ),
    buttonTheme: const ButtonThemeData(
      buttonColor: darkPrimaryColor,
      textTheme: ButtonTextTheme.primary,
    ),
  );
}
