import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import '../routes/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/gradient_text.dart';
import '../widgets/primary_button.dart';

class SigninScreen extends StatefulWidget {
  const SigninScreen({super.key});

  @override
  State<SigninScreen> createState() => _SigninScreenState();
}

class _SigninScreenState extends State<SigninScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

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
                        child: CustomTextField(
                          hintText: "+225    Ton numéro de téléphone",
                          type: TextFieldType.filled,
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          prefixIcon: const Icon(TablerIcons.phone,
                              color: AppColors.primaryOrange),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Veuillez entrer votre numéro de téléphone';
                            } else if (value.length != 10) {
                              return 'Le numéro doit contenir 10 chiffres';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10.0),
                        width: double.infinity,
                        child: PrimaryButton(
                          text: "Suivant",
                          onPressed: () {
                            if (_formKey.currentState?.validate() ?? false) {
                              debugPrint(_phoneController.text);
                              Navigator.pushNamed(context, AppRoutes.otpscreen,
                                  arguments: _phoneController.text);
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        "Ou",
                        style: AppTextStyles.body(),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () {
                            // Logique pour se connecter avec Google
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey[200],
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            elevation: 0,
                            side: BorderSide.none,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset('assets/images/gicon.png',
                                  height: 24),
                              const SizedBox(width: 20),
                              Text(
                                "Connecter avec Google",
                                style:
                                    AppTextStyles.body(color: AppColors.black),
                              ),
                            ],
                          ),
                        ),
                      ),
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
              return Container(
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
                child: ListView(
                  controller: scrollController,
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
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                      child: CustomTextField(
                        hintText: "+225    Ton numéro de téléphone",
                        type: TextFieldType.filled,
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        prefixIcon: ShaderMask(
                          shaderCallback: (bounds) {
                            return AppColors.linearGradient
                                .createShader(bounds);
                          },
                          child: const Icon(
                            TablerIcons.phone,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Veuillez entrer votre numéro de téléphone';
                          } else if (value.length != 10) {
                            return 'Le numéro doit contenir 10 chiffres';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                      width: double.infinity,
                      child: PrimaryButton(
                        text: "Suivant",
                        isDisabled: true,
                        onPressed: () {
                          // Logique pour passer à l'étape suivante
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      "Ou",
                      style: AppTextStyles.body(),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          // Logique pour se connecter avec Google
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[200],
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 0,
                          side: BorderSide.none,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset('assets/images/gicon.png', height: 24),
                            const SizedBox(width: 20),
                            Text(
                              "Connecter avec Google",
                              style: AppTextStyles.body(color: AppColors.black),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    PrimaryButton(
                        width: 249, text: "Se connecter", onPressed: () {}),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
