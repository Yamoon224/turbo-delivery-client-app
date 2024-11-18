import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/gradient_text.dart';
import '../widgets/primary_button.dart';

class ThirdStepResetPassword extends StatefulWidget {
  const ThirdStepResetPassword({super.key});

  @override
  State<ThirdStepResetPassword> createState() => _ThirdStepResetPasswordState();
}

class _ThirdStepResetPasswordState extends State<ThirdStepResetPassword> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Réinitialiser le mot de passe"),
      ),
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 150),
              // Champ du mot de passe
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                obscuringCharacter: '*',
                style: AppTextStyles.body(),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez saisir votre mot de passe';
                  }
                  if (value.length < 8) {
                    return 'Le mot de passe doit contenir au moins 8 caractères';
                  }
                  if (!RegExp(r'[A-Za-z]').hasMatch(value)) {
                    return 'Le mot de passe doit contenir au moins une lettre';
                  }
                  if (!RegExp(r'\d').hasMatch(value)) {
                    return 'Le mot de passe doit contenir au moins un chiffre';
                  }
                  if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(value)) {
                    return 'Le mot de passe doit contenir au moins un caractère spécial';
                  }
                  return null;
                },
                decoration: InputDecoration(
                  hintText: "Ancien mot de passe",
                  hintStyle: AppTextStyles.body(color: Colors.grey[500]!),
                  filled: true,
                  fillColor: Colors.grey[200],
                  prefixIcon: ShaderMask(
                    shaderCallback: (bounds) {
                      return AppColors.linearGradient.createShader(bounds);
                    },
                    child: const Icon(
                      TablerIcons.lock,
                      color: AppColors.primaryRed,
                    ),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? TablerIcons.eye_off : TablerIcons.eye,
                      color: AppColors.mediumGrey,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 12,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Champ de confirmation du mot de passe (même style)
              TextFormField(
                controller: _confirmPasswordController,
                obscureText: _obscureConfirmPassword,
                obscuringCharacter: '*',
                style: AppTextStyles.body(),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez confirmer votre mot de passe';
                  }
                  if (value != _passwordController.text) {
                    return 'Les mots de passe ne correspondent pas';
                  }
                  return null;
                },
                decoration: InputDecoration(
                  hintText: "Nouveau mot de passe",
                  hintStyle: AppTextStyles.body(color: Colors.grey[500]!),
                  filled: true,
                  fillColor: Colors.grey[200],
                  prefixIcon: ShaderMask(
                    shaderCallback: (bounds) {
                      return AppColors.linearGradient.createShader(bounds);
                    },
                    child: const Icon(
                      TablerIcons.lock,
                      color: AppColors.primaryRed,
                    ),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword
                          ? TablerIcons.eye_off
                          : TablerIcons.eye,
                      color: AppColors.mediumGrey,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureConfirmPassword = !_obscureConfirmPassword;
                      });
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 12,
                  ),
                ),
              ),
              const SizedBox(height: 30),
              Container(
                width: double.infinity,
                child: PrimaryButton(
                  text: "Réinitialiser le mot de passe",
                  onPressed: () {
                    if (_formKey.currentState?.validate() ?? false) {
                      // Ajouter ici la logique pour réinitialiser le mot de passe
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
