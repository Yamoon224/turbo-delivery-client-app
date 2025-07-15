import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:otp_text_field/otp_text_field.dart';
import 'package:otp_text_field/style.dart';
import 'package:provider/provider.dart';
import '../api/api_client.dart';
import '../providers/user_provider.dart';
import '../repositories/user_repository.dart';
import '../routes/app_routes.dart';
import '../services/api_service.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/custom_loading_overlay.dart';
import '../widgets/primary_button.dart';

class SecondStepResetPassword extends StatefulWidget {
  const SecondStepResetPassword({super.key});

  @override
  State<SecondStepResetPassword> createState() =>
      _SecondStepResetPasswordState();
}

class _SecondStepResetPasswordState extends State<SecondStepResetPassword> {
  final OtpFieldController _otpController = OtpFieldController();
  int _seconds = 60;
  Timer? _timer;
  bool _showResendLink = false;
  String codeOtp = "";
  bool _isLoading = false;
  final apiService = ApiService(UserRepository(ApiClient()));

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_seconds > 0) {
          _seconds--;
        } else {
          _showResendLink = true;
          timer.cancel();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Réinitialisation du mot de passe'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                Text(
                  "Un code de réinitialisation a été envoyé à votre adresse email",
                  style: AppTextStyles.body(color: AppColors.mediumGrey),
                ),
                const SizedBox(height: 100),
                Text(
                  "Entrer le code de vérification",
                  style: AppTextStyles.body(color: AppColors.mediumGrey),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 50),
                  child: OTPTextField(
                    controller: _otpController,
                    spaceBetween: 10,
                    length: 4,
                    width: MediaQuery.of(context).size.width,
                    fieldWidth: 40,
                    otpFieldStyle: OtpFieldStyle(
                      focusBorderColor: AppColors.primaryRed,
                    ),
                    fieldStyle: FieldStyle.box,
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      setState(() {
                        codeOtp = value;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 20),
                PrimaryButton(
                  text: "Vérifier",
                  onPressed: _isLoading
                      ? null
                      : () async {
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
                            final response =
                                await apiService.resetPasswordStepTwo(codeOtp);
                            Provider.of<UserProvider>(context, listen: false)
                                .updateUserFromJson(response['utilisateurM']);
                            debugPrint(response.toString());
                            Navigator.of(context).pop();
                            Navigator.of(context).pop();

                            Navigator.pushNamed(
                              context,
                              AppRoutes.finalstepresetpassword,
                            );
                          } catch (e) {
                            Navigator.of(context).pop();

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
                            print(e);
                          }
                        },
                ),
                const SizedBox(height: 20),
                _showResendLink
                    ? GestureDetector(
                        onTap: () {
                          // Logique de renvoi à implémenter
                        },
                        child: Center(
                          child: RichText(
                            text: TextSpan(
                                text: "Code non reçu ? ",
                                style: AppTextStyles.body(
                                    color: AppColors.mediumGrey),
                                children: const [
                                  TextSpan(
                                      text: "Renvoyer le code",
                                      style: TextStyle(
                                          color: AppColors.primaryOrange))
                                ]),
                          ),
                        ),
                      )
                    : Center(
                        child: RichText(
                          text: TextSpan(
                              text: "Renvoyer le code dans ",
                              style: AppTextStyles.body(
                                  color: AppColors.mediumGrey),
                              children: [
                                TextSpan(
                                    text: "$_seconds s",
                                    style: const TextStyle(
                                        color: AppColors.primaryOrange))
                              ]),
                        ),
                      )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
