import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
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

class PasswordSetScreen extends StatefulWidget {
  const PasswordSetScreen({super.key});

  @override
  State<PasswordSetScreen> createState() => _PasswordSetScreenState();
}

class _PasswordSetScreenState extends State<PasswordSetScreen> {
  final TextEditingController _passwordController = TextEditingController();
  final ApiService _apiService = ApiService(UserRepository(ApiClient()));
  bool _obscureText = true;
  bool _isPasswordValid = true;
  bool _hasMinLength = false;
  bool _hasLetter = false;
  bool _hasDigit = false;
  bool _hasSpecialChar = false;
  bool _showErrorMessage = false;
  bool _isLoading = false;
  bool _showSuccessMessage = false;

  void _validatePassword(String value) {
    setState(() {
      _hasMinLength = value.length >= 8;
      _hasLetter = RegExp(r'[A-Za-z]').hasMatch(value);
      _hasDigit = RegExp(r'\d').hasMatch(value);
      _hasSpecialChar = RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(value);
      _isPasswordValid =
          _hasMinLength && _hasLetter && _hasDigit && _hasSpecialChar;
    });
  }

  void _onSuivantPressed() async {
    setState(() {
      _showErrorMessage = true;
      if (_isPasswordValid) {
        _isLoading = true;
      }
    });

    if (_isPasswordValid) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Dialog(
          child: CustomLoadingOverlay(),
        ),
      );

      try {
        final response = await _apiService.setPassword(
            _passwordController.text,
            Provider.of<UserProvider>(context, listen: false)
                    .user
                    ?.phoneNumber ??
                '');

        Navigator.of(context).pop();

        Provider.of<UserProvider>(context, listen: false)
            .updateUserFromJson(response['user']);
        setState(() {
          _isLoading = false;
        });
        _showSuccessDialog();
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
            content: Text(
              "Une erreur s'est produite lors de la création du mot de passe",
              style: AppTextStyles.body(color: AppColors.white),
            ),
          ),
        );

        print(e);
      }
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Stack(
          children: [
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(20),
                height: 279,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    const Icon(
                      TablerIcons.circle_check_filled,
                      color: Colors.green,
                      size: 60,
                    ),
                    const SizedBox(height: 40),
                    Text(
                      "Ton profil a été créé avec succès !",
                      style: AppTextStyles.body(color: AppColors.mediumGrey)
                          .copyWith(decoration: TextDecoration.none),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    PrimaryButton(
                      text: "Suivant",
                      onPressed: () {
                        Navigator.of(context).pop(); // Ferme le dialogue
                        Navigator.pushNamed(context, AppRoutes.homescreen);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Définis un mot de passe",
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 20),
            child: Center(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 200),
                  Text(
                    "Au moins 8 caractères de chiffres et de lettres",
                    style: AppTextStyles.body(color: AppColors.mediumGrey),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _passwordController,
                    obscureText: _obscureText,
                    style: AppTextStyles.body(),
                    onChanged: _validatePassword,
                    decoration: InputDecoration(
                      hintText: "*********",
                      hintStyle:
                          AppTextStyles.body(color: AppColors.mediumGrey),
                      filled: true,
                      fillColor: _isPasswordValid
                          ? AppColors.lightGrey.withOpacity(0.3)
                          : AppColors.lightRed.withOpacity(0.1),
                      prefixIcon: const Icon(TablerIcons.lock,
                          color: AppColors.lightRed),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureText ? TablerIcons.eye_off : TablerIcons.eye,
                          color: AppColors.mediumGrey,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscureText = !_obscureText;
                          });
                        },
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: _isPasswordValid
                              ? Colors.transparent
                              : AppColors.lightRed,
                          width: 1.0,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: _isPasswordValid
                              ? Colors.transparent
                              : AppColors.lightRed,
                          width: 1.0,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: _isPasswordValid
                              ? Colors.transparent
                              : AppColors.lightRed,
                          width: 1.0,
                        ),
                      ),
                    ),
                  ),
                  // _buildCriteriaRow("Au moins 8 caractères", _hasMinLength),
                  // _buildCriteriaRow("Au moins une lettre", _hasLetter),
                  // _buildCriteriaRow("Au moins un chiffre", _hasDigit),
                  // _buildCriteriaRow(
                  //     "Au moins un caractère spécial", _hasSpecialChar),
                  // const SizedBox(height: 20),
                  if (_showErrorMessage && !_isPasswordValid)
                    Container(
                      margin: const EdgeInsets.only(top: 20),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10.0, vertical: 15),
                      decoration: BoxDecoration(
                        color: AppColors.lightRed.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Row(
                        children: [
                          SvgPicture.asset(
                            'assets/images/alerticon.svg',
                            height: 18,
                            width: 18,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              "Le mot de passe ne respecte pas les conditions mentionnées ci-dessus",
                              style:
                                  AppTextStyles.body(color: AppColors.lightRed),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 40),
                  PrimaryButton(
                    text: "Suivant",
                    onPressed: _isLoading ? null : _onSuivantPressed,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
