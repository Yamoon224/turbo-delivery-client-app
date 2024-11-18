import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:provider/provider.dart';
import 'package:turbodeliveryclient/repositories/user_repository.dart';

import '../api/api_client.dart';
import '../providers/user_provider.dart';
import '../routes/app_routes.dart';
import '../services/api_service.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/custom_loading_overlay.dart';
import '../widgets/primary_button.dart';

class FirstStepResetPassword extends StatefulWidget {
  const FirstStepResetPassword({super.key});

  @override
  State<FirstStepResetPassword> createState() => _FirstStepResetPasswordState();
}

class _FirstStepResetPasswordState extends State<FirstStepResetPassword> {
  // Ajout des variables manquantes
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  bool _isLoading = false;
  String phoneNumber = '';
  final apiService = ApiService(UserRepository(ApiClient()));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Réinitialiser le mot de passe"),
      ),
      body: SingleChildScrollView(
        child: Form(
          // Ajout du widget Form
          key: _formKey,
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Column(
              children: [
                const SizedBox(height: 200),
                Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: InternationalPhoneNumberInput(
                      textFieldController: _phoneController,
                      onInputChanged: (PhoneNumber number) {
                        setState(() {
                          phoneNumber = number.phoneNumber
                                  ?.replaceAll(RegExp(r'\D'), '') ??
                              '';
                          if (!phoneNumber.startsWith('225')) {
                            phoneNumber = '225$phoneNumber';
                          }
                        });
                      },
                      initialValue: PhoneNumber(
                        isoCode: 'CI',
                        phoneNumber: '+225',
                      ),
                      countries: const ['CI'],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez entrer votre numéro de téléphone';
                        }
                        String cleanNumber =
                            value.replaceAll(RegExp(r'\D'), '');
                        if (cleanNumber.length != 10) {
                          return 'Le numéro doit contenir 10 chiffres';
                        }
                        return null;
                      },
                      selectorTextStyle: AppTextStyles.body(),
                      selectorConfig: const SelectorConfig(
                          selectorType: PhoneInputSelectorType.DIALOG,
                          setSelectorButtonAsPrefixIcon: true,
                          leadingPadding: 12),
                      textStyle: AppTextStyles.body(),
                      ignoreBlank: false,
                      autoValidateMode: AutovalidateMode.onUserInteraction,
                      formatInput: true,
                      keyboardType: TextInputType.phone,
                      inputDecoration: InputDecoration(
                        hintText: "Ton numéro de téléphone",
                        // prefixIcon: const Icon(TablerIcons.phone,
                        //     color: AppColors.primaryOrange),

                        filled: true,
                        fillColor: Colors.grey[200],
                        border: InputBorder.none,
                        focusedErrorBorder: OutlineInputBorder(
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
                            vertical: 16, horizontal: 12),
                        hintStyle: AppTextStyles.body(color: Colors.grey[500]!),
                      ),
                    )
                    // CustomTextField(
                    //   hintText: "+225    Ton numéro de téléphone",
                    //   type: TextFieldType.filled,
                    //   controller: _phoneController,
                    //   keyboardType: TextInputType.phone,
                    //   prefixIcon: const Icon(TablerIcons.phone,
                    //       color: AppColors.primaryOrange),
                    //   validator: (value) {
                    //     if (value == null || value.isEmpty) {
                    //       return 'Veuillez entrer votre numéro de téléphone';
                    //     } else if (value.length != 10) {
                    //       return 'Le numéro doit contenir 10 chiffres';
                    //     }
                    //     return null;
                    //   },
                    // ),
                    ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0),
                  width: double.infinity,
                  child: PrimaryButton(
                    text: "Suivant",
                    onPressed: () async {
                      if (_formKey.currentState?.validate() ?? false) {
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
                          // final response =
                          //     await apiService.getUserOtp(phoneNumber);

                          // Provider.of<UserProvider>(context, listen: false)
                          //     .updateUserFromJson(response['user']);

                          // print(response);
                          Navigator.of(context).pop();

                          // Affiche le SnackBar de succès
                          // ScaffoldMessenger.of(context).showSnackBar(
                          //   SnackBar(
                          //     animation: CurvedAnimation(
                          //       parent: const AlwaysStoppedAnimation(1),
                          //       curve: Curves.elasticOut,
                          //     ),
                          //     duration: const Duration(seconds: 3),
                          //     margin: const EdgeInsets.symmetric(
                          //         horizontal: 20, vertical: 15),
                          //     behavior: SnackBarBehavior.floating,
                          //     elevation: 2,
                          //     shape: RoundedRectangleBorder(
                          //       borderRadius: BorderRadius.circular(15),
                          //     ),
                          //     content: Row(
                          //       children: [
                          //         const Icon(
                          //           TablerIcons.circle_check,
                          //           color: AppColors.white,
                          //         ),
                          //         const SizedBox(width: 20),
                          //         Text(
                          //           "Code OTP envoyé avec succès",
                          //           style: AppTextStyles.body(
                          //             color: AppColors.white,
                          //             fontWeight: "medium",
                          //           ),
                          //           textAlign: TextAlign.center,
                          //         ),
                          //       ],
                          //     ),
                          //   ),
                          // );

                          // setState(() {
                          //   _isLoading = false;
                          // });
                          Navigator.pushNamed(
                            context,
                            AppRoutes.thirdstepresetpassword,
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
                          // ScaffoldMessenger.of(context).showSnackBar(
                          //   SnackBar(
                          //     content: Text(
                          //       'Une erreur est survenue. Veuillez réessayer.',
                          //       style: AppTextStyles.body(
                          //           color: AppColors.white),
                          //     ),
                          //     duration: const Duration(seconds: 3),
                          //     behavior: SnackBarBehavior.floating,
                          //     shape: RoundedRectangleBorder(
                          //       borderRadius: BorderRadius.circular(10),
                          //     ),
                          //   ),
                          // );

                          print(e);
                        }
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
