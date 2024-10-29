import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/gradient_text.dart';
import '../widgets/primary_button.dart';

class CreateShopScreen extends StatefulWidget {
  const CreateShopScreen({super.key});

  @override
  State<CreateShopScreen> createState() => _CreateShopScreenState();
}

class _CreateShopScreenState extends State<CreateShopScreen> {
  File? _logoImage;
  bool _showWhatsappInput = false;
  final TextEditingController _phoneController = TextEditingController();

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _logoImage = File(image.path);
      });
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Créer un établissement'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GradientText(
                'Informations sur l’établissement',
                style: AppTextStyles.body(
                  size: "text4",
                  fontWeight: "bold",
                ),
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  const Icon(TablerIcons.building_store, size: 24),
                  const SizedBox(width: 8),
                  Text(
                    'Nom du magasin',
                    style: AppTextStyles.body(size: "text5"),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              SizedBox(
                height: 40,
                child: TextFormField(
                  style: AppTextStyles.body(),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.grey[100],
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              // Section logo
              Row(
                children: [
                  const Icon(TablerIcons.photo, size: 24),
                  const SizedBox(width: 8),
                  Text(
                    'Ajouter un logo',
                    style: AppTextStyles.body(size: "text5"),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                'Importez votre logo affirme votre crédibilité aux utilisateurs',
                style: AppTextStyles.body(color: AppColors.mediumGrey),
              ),
              const SizedBox(height: 5),
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  width: 65,
                  height: 65,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                    image: _logoImage != null
                        ? DecorationImage(
                            image: FileImage(_logoImage!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: _logoImage == null
                      ? const Icon(
                          TablerIcons.photo_plus,
                          size: 40,
                          color: Colors.grey,
                        )
                      : null,
                ),
              ),

              const SizedBox(height: 20),

              // Section Description
              Row(
                children: [
                  const Icon(TablerIcons.info_circle, size: 24),
                  const SizedBox(width: 8),
                  Text(
                    'Ajouter une description',
                    style: AppTextStyles.body(size: "text5"),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                'Présentez vos services et votre activité aux utilisateurs',
                style: AppTextStyles.body(color: AppColors.mediumGrey),
              ),
              const SizedBox(height: 5),
              TextFormField(
                maxLines: 4,
                style: AppTextStyles.body(fontWeight: "bold"),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.grey[100],
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Section Emplacement
              Row(
                children: [
                  const Icon(TablerIcons.map_pin, size: 24),
                  const SizedBox(width: 8),
                  Text(
                    'Ajouter un emplacement',
                    style: AppTextStyles.body(size: "text5"),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                'Donnez votre position pour aider vos clients à vous retrouver',
                style: AppTextStyles.body(color: AppColors.mediumGrey),
              ),
              const SizedBox(height: 10),
              Container(
                height: 100,
                decoration: BoxDecoration(
                  image: const DecorationImage(
                    image: AssetImage('assets/images/mappic.png'),
                    fit: BoxFit.cover,
                  ),
                  borderRadius: BorderRadius.circular(15),
                ),
                // Ici vous pouvez ajouter votre widget de carte
              ),

              const SizedBox(height: 20),

              // Section Contacts
              GradientText(
                'Contacts',
                style: AppTextStyles.body(
                  size: "text4",
                  fontWeight: "bold",
                ),
              ),
              const SizedBox(height: 15),

              // Chat Turbo Delivery
              Container(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Image.asset('assets/images/mespic.png'),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Chats de Turbo Delivery',
                            style: AppTextStyles.body(
                              color: Colors.grey,
                              size: "text5",
                            ),
                          ),
                          Row(
                            children: [
                              Icon(
                                TablerIcons.check,
                                color: Colors.grey[400]!,
                                size: 15,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                'Déjà appliqué',
                                style: AppTextStyles.body(
                                  color: Colors.grey[400]!,
                                  size: "text7",
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 15),

              // WhatsApp
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _showWhatsappInput = !_showWhatsappInput;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: [
                          Image.asset('assets/images/whapic.png'),
                          const SizedBox(width: 12),
                          Text(
                            'Joindre un numéro WhatsApp',
                            style: AppTextStyles.body(size: "text5"),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_showWhatsappInput) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Associez votre numéro Whatsapp ou Whatsapp Business et consultez vos messages pour obtenir le code de confirmation',
                            style:
                                AppTextStyles.body(color: AppColors.mediumGrey),
                          ),
                          const SizedBox(height: 15),
                          CustomTextField(
                            hintText: "+225    Ton numéro de téléphone",
                            type: TextFieldType.filled,
                            controller: _phoneController,
                            suffixIcon: Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: PrimaryButton(
                                height: 40,
                                width: 80,
                                text: "Vérifier",
                                onPressed: () {},
                              ),
                            ),
                            keyboardType: TextInputType.phone,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Veuillez entrer votre numéro de téléphone';
                              } else if (value.length != 10) {
                                return 'Le numéro doit contenir 10 chiffres';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 30),
              PrimaryButton(
                text: 'Envoyer pour examination',
                onPressed: () async {
                  final navigatorContext = Navigator.of(context);
                  navigatorContext.pop();

                  await Future.delayed(const Duration(seconds: 5));

                  if (navigatorContext.context.mounted) {
                    showDialog(
                      context: navigatorContext.context,
                      barrierDismissible: false,
                      builder: (BuildContext context) {
                        return Align(
                          alignment: Alignment.bottomCenter,
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 60,
                                    height: 60,
                                    decoration: BoxDecoration(
                                      color: AppColors.lightGreen,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.1),
                                          blurRadius: 10,
                                          spreadRadius: 1,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      TablerIcons.check,
                                      color: Colors.white,
                                      size: 40,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    'Félicitations',
                                    style: AppTextStyles.body(
                                      size: "text4",
                                      fontWeight: "bold",
                                    ).copyWith(
                                      decoration: TextDecoration.none,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'Votre compte a été créé avec succès !',
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.body(
                                      color: AppColors.mediumGrey,
                                    ).copyWith(
                                      decoration: TextDecoration.none,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  PrimaryButton(
                                    text: 'Suivant',
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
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
