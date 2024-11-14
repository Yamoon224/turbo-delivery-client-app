import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import '../routes/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/gradient_text.dart';
import '../widgets/primary_button.dart';

class RateScreen extends StatefulWidget {
  const RateScreen({super.key});

  @override
  State<RateScreen> createState() => _RateScreenState();
}

class _RateScreenState extends State<RateScreen> {
  String? selectedReason;
  String explanation = '';
  int rating = 0; // Ajout de la variable pour stocker la note

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Noter la course"),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Ajout du système d'étoiles
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return GestureDetector(
                    onTap: () => setState(() => rating = index + 1),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: ShaderMask(
                        shaderCallback: (Rect bounds) {
                          return rating > index
                              ? AppColors.linearGradient.createShader(bounds)
                              : const LinearGradient(
                                  colors: [
                                    AppColors.lightGrey,
                                    AppColors.lightGrey
                                  ],
                                ).createShader(bounds);
                        },
                        child: const Icon(
                          TablerIcons.star,
                          size: 30,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),
              _buildReasonOption("Livraison rapide"),
              _buildReasonOption("Impossible de contacter le coursier"),
              _buildReasonOption("Mauvaise adresse affichée"),
              _buildReasonOption("Le coursier n’est pas venu à temps"),
              _buildReasonOption("Le plat est froid"),
              const SizedBox(height: 16),
              GradientText(
                "Autres",
                style: AppTextStyles.body(size: "text4", fontWeight: "bold"),
              ),
              const SizedBox(height: 16),
              TextField(
                style: AppTextStyles.body(),
                decoration: InputDecoration(
                  hintText: "Donnez un autre raison",
                  enabledBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: AppColors.lightGrey),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: AppColors.lightGrey),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  border: OutlineInputBorder(
                    borderSide: const BorderSide(color: AppColors.lightGrey),
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                maxLines: 3,
                onChanged: (value) => setState(() => explanation = value),
              ),
              const Spacer(),
              PrimaryButton(
                text: "Envoyer",
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, AppRoutes.orderdonescreen);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReasonOption(String reason) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(reason, style: AppTextStyles.body()),
      leading: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          gradient: selectedReason == reason ? AppColors.linearGradient : null,
          borderRadius: BorderRadius.circular(6),
          border: selectedReason != reason
              ? Border.all(color: AppColors.lightGrey)
              : null,
        ),
        child: const Icon(
          TablerIcons.check,
          color: Colors.white,
          size: 15,
        ),
      ),
      onTap: () {
        setState(() {
          selectedReason = selectedReason == reason ? null : reason;
        });
      },
    );
  }
}
