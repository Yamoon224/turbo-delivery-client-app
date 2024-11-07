import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/gradient_text.dart';
import '../widgets/primary_button.dart';

class CancelOrderScreen extends StatefulWidget {
  const CancelOrderScreen({super.key});

  @override
  State<CancelOrderScreen> createState() => _CancelOrderScreenState();
}

class _CancelOrderScreenState extends State<CancelOrderScreen> {
  String? selectedReason;
  String explanation = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pourquoi voulez vous annuler ?"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GradientText(
              "Veuillez sélectionner les raisons ?",
              style: AppTextStyles.body(size: "text4", fontWeight: "bold"),
            ),
            const SizedBox(height: 16),
            _buildReasonOption("Livraison tardive"),
            _buildReasonOption("Impossible de contacter le livreur"),
            _buildReasonOption("Mauvaise adresse affichée"),
            _buildReasonOption("Prix défavorable"),
            _buildReasonOption("Je veux commander un autre restaurant"),
            _buildReasonOption("Je veux juste annuler la commande"),
            const SizedBox(height: 16),
            GradientText(
              "Autres",
              style: AppTextStyles.body(size: "text4", fontWeight: "bold"),
            ),
            const SizedBox(height: 16),
            TextField(
              style: AppTextStyles.body(),
              decoration: InputDecoration(
                hintText: "Explique en quelques lignes le soucis",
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
              },
            ),
          ],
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
