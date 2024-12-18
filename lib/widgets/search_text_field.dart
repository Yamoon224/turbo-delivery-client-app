import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';

Widget buildSearchField({
  String hintText = "Chercher dans l'historique",
  required ValueChanged<String> onChanged,

}) {
  return TextField(
    style: AppTextStyles.body(),
    decoration: InputDecoration(
      hintText: hintText,
      filled: true,
      fillColor: AppColors.white,
      hintStyle: AppTextStyles.body(color: AppColors.mediumGrey),
      prefixIcon: const Icon(TablerIcons.search, size: 25),
      border: _buildInputBorder(),
      enabledBorder: _buildInputBorder(),
      focusedBorder: _buildInputBorder(),
      disabledBorder: _buildInputBorder(),
    ),
    onChanged: onChanged,
  );
}

OutlineInputBorder _buildInputBorder() {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(15),
    borderSide: const BorderSide(color: AppColors.lightGrey),
  );
}
