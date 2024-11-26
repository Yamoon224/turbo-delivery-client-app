import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:provider/provider.dart';

import '../api/api_client.dart';
import '../providers/user_provider.dart';
import '../repositories/user_repository.dart';
import '../routes/app_routes.dart';
import '../services/api_service.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/custom_loading_overlay.dart';
import '../widgets/gradient_text.dart';
import '../widgets/primary_button.dart';

class FinalStepResetPassword extends StatefulWidget {
  const FinalStepResetPassword({super.key});

  @override
  State<FinalStepResetPassword> createState() => _FinalStepResetPasswordState();
}

class _FinalStepResetPasswordState extends State<FinalStepResetPassword> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _obscureConfirmPassword = true;
  final apiService = ApiService(UserRepository(ApiClient()));

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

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
                  hintText: "Confirmer le mot de passe",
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
              PrimaryButton(
                width: double.infinity,
                text: "Confirmer le mot de passe",
                onPressed: () async {
                  if (_formKey.currentState?.validate() ?? false) {
                    try {
                      setState(() {
                        _isLoading = true;
                      });
                      // Afficher le dialogue de chargement
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (context) => const Dialog(
                          child: CustomLoadingOverlay(),
                        ),
                      );
                      final phoneNumber =
                          Provider.of<UserProvider>(context, listen: false)
                              .user
                              ?.phoneNumber;
                      final response = await apiService.resetPasswordStepFinal(
                          _passwordController.text, phoneNumber ?? '');

                      print(response);
                      Navigator.of(context).pop();
                      Provider.of<UserProvider>(context, listen: false)
                          .updateUserFromJson(response);
                      Navigator.pop(context);
                      Navigator.pop(context);
                    } catch (e) {
                      //Navigator.of(context).pop();

                      setState(() {
                        _isLoading = false;
                      });

                      // Afficher le SnackBar avec le message d'erreur
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          animation: CurvedAnimation(
                            parent: const AlwaysStoppedAnimation(1),
                            curve: Curves.elasticOut,
                          ),
                          duration: const Duration(seconds: 3),
                          margin: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 15),
                          behavior: SnackBarBehavior.floating,
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          content: Row(
                            children: [
                              const Icon(
                                TablerIcons.alert_circle,
                                color: AppColors.white,
                              ),
                              const SizedBox(width: 20),
                              Text(
                                (e as ValidationException).message,
                                style: AppTextStyles.body(
                                  color: AppColors.white,
                                  fontWeight: "medium",
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
