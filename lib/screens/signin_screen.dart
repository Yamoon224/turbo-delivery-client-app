import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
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
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:provider/provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:math' show pi, sin;

class SigninScreen extends StatefulWidget {
  const SigninScreen({super.key});

  @override
  State<SigninScreen> createState() => _SigninScreenState();
}

class _SigninScreenState extends State<SigninScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _phoneController = TextEditingController();
  PhoneNumber number = PhoneNumber(isoCode: 'FR');
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String phoneNumber = '';
  bool isValidNumber = false;
  bool _isLoading = false;
  final apiService = ApiService(UserRepository(ApiClient()));
  final TextEditingController _loginPhoneController = TextEditingController();
  final TextEditingController _loginPasswordController =
      TextEditingController();
  bool _obscureLoginText = true;
  String loginPhoneNumber = '';
  final _loginFormKey = GlobalKey<FormState>();
  final _storage = const FlutterSecureStorage();

  late AnimationController _bounceController;
  bool _isAtMinSize = true;

  @override
  void initState() {
    super.initState();

    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Inscription",
          style: AppTextStyles.body(size: "text5"),
        ),
      ),
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20),
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      GradientText(
                        "Prêt à commander",
                        style: AppTextStyles.title(),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "Créez d’abord votre compte, c’est simple",
                        style: AppTextStyles.body(),
                      ),
                      const SizedBox(height: 140),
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
                            autoValidateMode:
                                AutovalidateMode.onUserInteraction,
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
                              hintStyle:
                                  AppTextStyles.body(color: Colors.grey[500]!),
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
                                final response =
                                    await apiService.getUserOtp(phoneNumber);

                                Provider.of<UserProvider>(context,
                                        listen: false)
                                    .updateUserFromJson(response['user']);
                                print(Provider.of<UserProvider>(context,
                                        listen: false)
                                    .user
                                    ?.phoneNumber);
                                print(response);
                                Navigator.of(context).pop();

                                // Affiche le SnackBar de succès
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
                                          TablerIcons.circle_check,
                                          color: AppColors.white,
                                        ),
                                        const SizedBox(width: 20),
                                        Text(
                                          "Code OTP envoyé avec succès",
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
                                  _isLoading = false;
                                });
                                Navigator.pushNamed(
                                    context, AppRoutes.otpscreen,
                                    arguments: phoneNumber);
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
                      // const SizedBox(height: 20),
                      // Text(
                      //   "Ou",
                      //   style: AppTextStyles.body(),
                      //   textAlign: TextAlign.center,
                      // ),
                      // const SizedBox(height: 20),
                      // SizedBox(
                      //   width: double.infinity,
                      //   height: 50,
                      //   child: ElevatedButton(
                      //     onPressed: () {
                      //       // Logique pour se connecter avec Google
                      //     },
                      //     style: ElevatedButton.styleFrom(
                      //       backgroundColor: Colors.grey[200],
                      //       shape: RoundedRectangleBorder(
                      //         borderRadius: BorderRadius.circular(10),
                      //       ),
                      //       elevation: 0,
                      //       side: BorderSide.none,
                      //     ),
                      //     child: Row(
                      //       mainAxisAlignment: MainAxisAlignment.center,
                      //       children: [
                      //         Image.asset('assets/images/gicon.png',
                      //             height: 24),
                      //         const SizedBox(width: 20),
                      //         Text(
                      //           "Connecter avec Google",
                      //           style:
                      //               AppTextStyles.body(color: AppColors.black),
                      //         ),
                      //       ],
                      //     ),
                      //   ),
                      // ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          DraggableScrollableSheet(
            initialChildSize: 0.1,
            minChildSize: 0.1,
            maxChildSize: 1.0,
            builder: (BuildContext context, ScrollController scrollController) {
              scrollController.addListener(() {
                if (scrollController.offset <= 0 && !_isAtMinSize) {
                  setState(() => _isAtMinSize = true);
                } else if (scrollController.offset > 0 && _isAtMinSize) {
                  setState(() => _isAtMinSize = false);
                }
              });

              return AnimatedBuilder(
                animation: _bounceController,
                builder: (context, child) {
                  return Transform.translate(
                    offset: _isAtMinSize
                        ? Offset(0, sin(_bounceController.value * pi) * 8)
                        : const Offset(0, 0),
                    child: child!,
                  );
                },
                child: Container(
                  padding: const EdgeInsets.only(left: 20, right: 10, top: 20),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(50),
                      topRight: Radius.circular(50),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.black.withOpacity(0.1),
                        offset: const Offset(0, -1),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Form(
                    key: _loginFormKey,
                    child: ListView(
                      controller: scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      children: [
                        Text(
                          "Si tu as déjà un compte glisse vers le haut",
                          style: AppTextStyles.body(),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 40),
                        Center(
                          child: GradientText(
                            "C'est comment ?",
                            style: AppTextStyles.title(),
                          ),
                        ),
                        Text(
                          "connecte toi, c'est simple",
                          style: AppTextStyles.body(),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 120),
                        InternationalPhoneNumberInput(
                          textFieldController: _loginPhoneController,
                          onInputChanged: (PhoneNumber number) {
                            setState(() {
                              loginPhoneNumber = number.phoneNumber
                                      ?.replaceAll(RegExp(r'\D'), '') ??
                                  '';
                              if (!loginPhoneNumber.startsWith('225')) {
                                loginPhoneNumber = '225$loginPhoneNumber';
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
                            leadingPadding: 12,
                          ),
                          textStyle: AppTextStyles.body(),
                          ignoreBlank: false,
                          autoValidateMode: AutovalidateMode.onUserInteraction,
                          formatInput: true,
                          keyboardType: TextInputType.phone,
                          inputDecoration: InputDecoration(
                            hintText: "Ton numéro de téléphone",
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
                            hintStyle:
                                AppTextStyles.body(color: Colors.grey[500]!),
                          ),
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _loginPasswordController,
                          obscureText: _obscureLoginText,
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
                            if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]')
                                .hasMatch(value)) {
                              return 'Le mot de passe doit contenir au moins un caractère spécial';
                            }
                            return null;
                          },
                          decoration: InputDecoration(
                            hintText: "*********",
                            hintStyle:
                                AppTextStyles.body(color: Colors.grey[500]!),
                            filled: true,
                            fillColor: Colors.grey[200],
                            prefixIcon: ShaderMask(
                              shaderCallback: (bounds) {
                                return AppColors.linearGradient
                                    .createShader(bounds);
                              },
                              child: const Icon(TablerIcons.lock,
                                  color: AppColors.primaryRed),
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureLoginText
                                    ? TablerIcons.eye_off
                                    : TablerIcons.eye,
                                color: AppColors.mediumGrey,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscureLoginText = !_obscureLoginText;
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
                                vertical: 16, horizontal: 12),
                          ),
                        ),
                        const SizedBox(height: 20),
                        PrimaryButton(
                          width: double.infinity,
                          text: "Se connecter",
                          onPressed: () async {
                            if (_loginFormKey.currentState!.validate()) {
                              setState(() {
                                _isLoading = true;
                              });

                              showDialog(
                                context: context,
                                barrierDismissible: false,
                                builder: (context) => const Dialog(
                                  child: CustomLoadingOverlay(),
                                ),
                              );

                              try {
                                final response = await apiService.loginUser(
                                    loginPhoneNumber,
                                    _loginPasswordController.text);

                                Provider.of<UserProvider>(context,
                                        listen: false)
                                    .updateUserFromJson(response['user']);

                                // Sauvegarder le token
                                await _storage.write(
                                    key: 'authToken',
                                    value: response['authToken']);

                                Navigator.of(context)
                                    .pop(); // Ferme le dialogue de chargement

                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Row(
                                      children: [
                                        const Icon(TablerIcons.circle_check,
                                            color: AppColors.white),
                                        const SizedBox(width: 20),
                                        Text(
                                          "Connexion réussie",
                                          style: AppTextStyles.body(
                                            color: AppColors.white,
                                            fontWeight: "medium",
                                          ),
                                        ),
                                      ],
                                    ),
                                    elevation: 2,
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    margin: const EdgeInsets.all(20),
                                  ),
                                );
                                setState(() {
                                  _isLoading = false;
                                });

                                Navigator.pushReplacementNamed(
                                    context, AppRoutes.homescreen);

                                // ... reste du code de connexion ...
                              } catch (e) {
                                Navigator.of(context).pop();

                                setState(() {
                                  _isLoading = false;
                                });
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Row(
                                      children: [
                                        const Icon(TablerIcons.alert_circle,
                                            color: AppColors.white),
                                        const SizedBox(width: 20),
                                        Text(
                                          (e is ValidationException)
                                              ? e.message
                                              : "Identifiants incorrects",
                                          style: AppTextStyles.body(
                                            color: AppColors.white,
                                            fontWeight: "medium",
                                          ),
                                        ),
                                      ],
                                    ),
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    margin: const EdgeInsets.all(20),
                                  ),
                                );
                              }
                            }
                          },
                        ),
                        const SizedBox(
                          height: 15,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text("Mot de passe oublié ? ",
                                style: AppTextStyles.body(
                                    color: AppColors.mediumGrey)),
                            GestureDetector(
                              onTap: () {
                                Navigator.pushNamed(
                                    context, AppRoutes.firststepresetpassword);
                              },
                              child: GradientText(
                                "Réinitialiser le mot de passe",
                                style: AppTextStyles.body(
                                    color: AppColors.primaryOrange),
                              ),
                            )
                          ],
                        ),

                        // Text(
                        //   "Ou",
                        //   style: AppTextStyles.body(),
                        //   textAlign: TextAlign.center,
                        // ),
                        // const SizedBox(height: 20),
                        // SizedBox(
                        //   width: double.infinity,
                        //   height: 50,
                        //   child: ElevatedButton(
                        //     onPressed: () {
                        //       // Logique pour se connecter avec Google
                        //     },
                        //     style: ElevatedButton.styleFrom(
                        //       backgroundColor: Colors.grey[200],
                        //       shape: RoundedRectangleBorder(
                        //         borderRadius: BorderRadius.circular(10),
                        //       ),
                        //       elevation: 0,
                        //       side: BorderSide.none,
                        //     ),
                        //     child: Row(
                        //       mainAxisAlignment: MainAxisAlignment.center,
                        //       children: [
                        //         Image.asset('assets/images/gicon.png', height: 24),
                        //         const SizedBox(width: 20),
                        //         Text(
                        //           "Connecter avec Google",
                        //           style: AppTextStyles.body(color: AppColors.black),
                        //         ),
                        //       ],
                        //     ),
                        //   ),
                        // ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
