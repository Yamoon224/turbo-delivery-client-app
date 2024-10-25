import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/primary_button.dart';

class ThirdPartyInformationsScreen extends StatefulWidget {
  const ThirdPartyInformationsScreen({super.key});

  @override
  State<ThirdPartyInformationsScreen> createState() =>
      _ThirdPartyInformationsScreenState();
}

class _ThirdPartyInformationsScreenState
    extends State<ThirdPartyInformationsScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Envoyer à une tierce personne"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTextField(
              'Nom du destinataire',
              _nameController,
              const Icon(
                TablerIcons.user,
                color: AppColors.mediumGrey,
              ),
            ),
            _buildTextField(
                '+225 Entrez le numéro de téléphone',
                _phoneController,
                const Icon(
                  TablerIcons.phone,
                  color: AppColors.mediumGrey,
                ),
                suffixIcon: Container(
                  padding: const EdgeInsets.all(5),
                  margin: const EdgeInsets.only(right: 15),
                  decoration: const BoxDecoration(
                    gradient: AppColors.linearGradient,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(TablerIcons.address_book,
                      size: 20, color: AppColors.white),
                )),
            const Spacer(),
            PrimaryButton(
              onPressed: () {
                final result = {
                  'name': _nameController.text,
                  'phone': _phoneController.text,
                };
                Navigator.pop(context, result);
              },
              text: "Enregister",
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Widget _buildTextField(
    String hintText,
    TextEditingController controller,
    Widget? prefixIcon, {
    Widget? suffixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          style: AppTextStyles.body(),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: AppTextStyles.body(color: AppColors.mediumGrey),
            filled: true,
            fillColor: AppColors.textFieldColor,
            prefixIcon: prefixIcon,
            suffixIcon: suffixIcon,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none),
            contentPadding:
                const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
