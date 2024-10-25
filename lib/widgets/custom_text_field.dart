import 'package:flutter/material.dart';

import '../utils/app_text_styles.dart';

enum TextFieldType { outlined, filled }

class CustomTextField extends StatelessWidget {
  final String hintText;
  final TextEditingController controller;
  final TextFieldType type;
  final bool obscureText;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final Widget? prefixIcon;
  final Widget? suffixIcon;

  const CustomTextField({
    Key? key,
    required this.hintText,
    required this.controller,
    this.type = TextFieldType.outlined,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.prefixIcon,
    this.suffixIcon,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        filled: type == TextFieldType.filled,
        fillColor: type == TextFieldType.filled ? Colors.grey[200] : null,
        border: type == TextFieldType.outlined
            ? OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide(
                  color: Theme.of(context).primaryColor,
                ),
              )
            : InputBorder.none,
        enabledBorder: type == TextFieldType.filled
            ? OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              )
            : OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide(
                  color: Theme.of(context).primaryColor.withOpacity(0.5),
                ),
              ),
        focusedBorder: type == TextFieldType.filled
            ? OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              )
            : OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide(
                  color: Theme.of(context).primaryColor,
                  width: 2,
                ),
              ),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        hintStyle: AppTextStyles.body(color: Colors.grey[500]!),
      ),
    );
  }
}
