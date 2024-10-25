import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:image_picker/image_picker.dart';
// Ajoutez cette importation
import 'dart:io'; // Ajoutez cette importation

import '../routes/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/gradient_text.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final TextEditingController _nameController =
      TextEditingController(text: 'Kakou');
  final TextEditingController _firstNameController =
      TextEditingController(text: 'Samuel');
  final TextEditingController _birthDateController =
      TextEditingController(text: '10-08-1980');
  final TextEditingController _residenceController =
      TextEditingController(text: 'Abidjan');
  final TextEditingController _emailController =
      TextEditingController(text: 'samuelkakou@gmail.com');
  final TextEditingController _passwordController =
      TextEditingController(text: 'password123');
  final TextEditingController _cityController =
      TextEditingController(text: 'Abidjan');
  final TextEditingController _countryController =
      TextEditingController(text: 'Côte d’Ivoire');

  File? _profileImage; // Ajoutez cette ligne

  bool _isEditing = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Compte'),
        actions: [
          if (_isEditing)
            TextButton(
              onPressed: () {
                setState(() {
                  _isEditing = false;
                });
                Navigator.of(context)
                    .pushReplacementNamed(AppRoutes.accountscreen);
              },
              child: GradientText(
                'Enregistrer',
                style: AppTextStyles.body(),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Stack(
                children: [
                  SizedBox(
                    width: 120,
                    height: 120,
                    child: CircleAvatar(
                      radius: 60,
                      backgroundImage: _profileImage != null
                          ? FileImage(_profileImage!)
                          : const AssetImage('assets/images/profil.jpeg')
                              as ImageProvider,
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          gradient: AppColors.linearGradient,
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Icon(TablerIcons.edit,
                              color: Colors.white, size: 24),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _buildTextField('Nom', _nameController.text, _nameController,
                (value) {
              if (value == null || value.isEmpty) {
                return 'Le nom est requis';
              }
              return null;
            }),
            _buildTextField(
                'Prénom', _firstNameController.text, _firstNameController,
                (value) {
              if (value == null || value.isEmpty) {
                return 'Le prénom est requis';
              }
              return null;
            }),
            _buildTextField('Date de naissance', _birthDateController.text,
                _birthDateController, (value) {
              if (value == null || value.isEmpty) {
                return 'La date de naissance est requise';
              }
              return null;
            }),
            _buildTextField('Lieu d\'habitation', _residenceController.text,
                _residenceController, (value) {
              if (value == null || value.isEmpty) {
                return 'Le lieu d\'habitation est requis';
              }
              return null;
            }),
            _buildTextField(
                'Adresse mail', _emailController.text, _emailController,
                (value) {
              if (value == null || value.isEmpty) {
                return 'L\'adresse mail est requise';
              }
              return null;
            }),
            _buildTextField(
                'Mot de passe', _passwordController.text, _passwordController,
                (value) {
              if (value == null || value.isEmpty) {
                return 'Le mot de passe est requis';
              }
              return null;
            }, obscureText: true),
            _buildTextField('Ville', _cityController.text, _cityController,
                (value) {
              if (value == null || value.isEmpty) {
                return 'La ville est requise';
              }
              return null;
            }),
            _buildTextField('Pays', _countryController.text, _countryController,
                (value) {
              if (value == null || value.isEmpty) {
                return 'Le pays est requis';
              }
              return null;
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String label, String initialValue,
      TextEditingController controller, String? Function(String?)? validator,
      {bool obscureText = false}) {
    return Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTextStyles.body()),
            const SizedBox(height: 8),
            TextFormField(
              controller: controller,
              obscureText: obscureText,
              obscuringCharacter: '-',
              validator: validator,
              style: AppTextStyles.body(fontWeight: "bold"),
              decoration: InputDecoration(
                hintText: initialValue,
                filled: true,
                fillColor: AppColors.textFieldColor,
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
                hintStyle: TextStyle(color: Colors.grey[500]),
              ),
              onChanged: (value) {
                if (!_isEditing) {
                  setState(() {
                    _isEditing = true;
                  });
                }
              },
            )
          ],
        ));
  }

  Widget _buildDocumentImage(String assetPath) {
    return Container(
      width: 80,
      height: 50,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(assetPath),
          fit: BoxFit.cover,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _profileImage = File(image.path);
        _isEditing = true;
      });
    }
  }
}
