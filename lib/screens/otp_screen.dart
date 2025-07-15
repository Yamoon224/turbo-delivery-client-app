import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:otp_text_field/otp_text_field.dart';
import 'package:otp_text_field/style.dart';
import 'package:provider/provider.dart';
import 'package:turbodeliveryclient/routes/app_routes.dart';

import '../api/api_client.dart';
import '../providers/user_provider.dart';
import '../repositories/user_repository.dart';
import '../services/api_service.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/custom_loading_overlay.dart';
import '../widgets/primary_button.dart';

class OtpScreen extends StatefulWidget {
  final String? phoneNumber;
  const OtpScreen({super.key, this.phoneNumber});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final OtpFieldController _otpController = OtpFieldController();
  int _seconds = 60;
  Timer? _timer;
  bool _showResendLink = false;
  String codeOtp = "";
  bool _isLoading = false;
  final ApiService _apiService = ApiService(UserRepository(ApiClient()));
  final UserProvider _userProvider = UserProvider();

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

  void _resendCode() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Appel API pour renvoyer le code
      final response = await _apiService.getUserOtp(widget.phoneNumber ?? '');
      print(response);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          animation: CurvedAnimation(
            parent: const AlwaysStoppedAnimation(1),
            curve: Curves.elasticOut,
          ),
          duration: const Duration(seconds: 3),
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          behavior: SnackBarBehavior.floating,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          content: Row(
            children: [
              const Icon(
                TablerIcons.circle_check,
                color: AppColors.white,
              ),
              const SizedBox(width: 20),
              Text(
                "Code de vérification renvoyé !",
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

      setState(() {
        _seconds = 60;
        _showResendLink = false;
        _isLoading = false;
      });

      _startTimer();
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          animation: CurvedAnimation(
            parent: const AlwaysStoppedAnimation(1),
            curve: Curves.elasticOut,
          ),
          duration: const Duration(seconds: 3),
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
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

  void _onSuivantPressed() async {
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

    try {
      final response = await _apiService.verifyOtp(codeOtp);
      Provider.of<UserProvider>(context, listen: false)
          .updateUserFromJson(response['user']);

      // Fermer le dialogue
      Navigator.of(context).pop();

      setState(() {
        _isLoading = false;
      });
      Navigator.pushNamed(context, AppRoutes.profilcreation);
    } catch (e) {
      Navigator.of(context).pop();

      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          animation: CurvedAnimation(
            parent: const AlwaysStoppedAnimation(1),
            curve: Curves.elasticOut,
          ),
          duration: const Duration(seconds: 3),
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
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

    // Fermer le dialogue
    // Navigator.of(context).pop();

    // setState(() {
    //   _isLoading = false;
    // });

    // Logique pour passer à l'étape suivante
  }

  @override
  Widget build(BuildContext context) {
    final phoneNumber = widget.phoneNumber;
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Vérification du numéro",
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          // Ajout de SingleChildScrollView
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                Text(
                  "Un message WhatsApp de vérification a été envoyé au",
                  style: AppTextStyles.body(color: AppColors.mediumGrey),
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: Row(
                    children: [
                      Container(
                        height: 30,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(70),
                            color: AppColors.lightGrey.withOpacity(0.5)),
                        child: Center(
                          child: Text(
                            // Modification ici pour éviter l'erreur si phoneNumber est vide
                            phoneNumber != null && phoneNumber.isNotEmpty
                                ? "+ $phoneNumber"
                                : "+",
                            style: AppTextStyles.body(
                                color: Colors.red, fontWeight: "bold"),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        height: 30,
                        width: 30,
                        decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.lightOrange),
                        child: const Center(
                            child: Icon(
                          TablerIcons.edit,
                          color: AppColors.white,
                          size: 20,
                        )),
                      )
                    ],
                  ),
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
                    keyboardType: TextInputType.phone,
                    onChanged: (value) {
                      setState(() {
                        codeOtp = value;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 20),
                PrimaryButton(
                  text: "Suivant",
                  onPressed: _isLoading ? null : _onSuivantPressed,
                ),
                const SizedBox(height: 20),
                _showResendLink
                    ? GestureDetector(
                        onTap: _resendCode,
                        child: Center(
                          child: RichText(
                              strutStyle: const StrutStyle(fontSize: 12),
                              text: TextSpan(
                                  text: "Code non reçu ? ",
                                  style: AppTextStyles.body(
                                      color: AppColors.mediumGrey),
                                  children: const [
                                    TextSpan(
                                        text: "Renvoyer le code",
                                        style: const TextStyle(
                                            color: AppColors.primaryOrange))
                                  ])),
                        ),
                      )
                    : GestureDetector(
                        onTap: _resendCode,
                        child: Center(
                          child: RichText(
                              strutStyle: const StrutStyle(fontSize: 12),
                              text: TextSpan(
                                  text: "Renvoyer le code dans ",
                                  style: AppTextStyles.body(
                                      color: AppColors.mediumGrey),
                                  children: [
                                    TextSpan(
                                        text: "$_seconds s",
                                        style: const TextStyle(
                                            color: AppColors.primaryOrange))
                                  ])),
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
