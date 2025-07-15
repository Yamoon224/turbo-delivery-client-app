import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:image_picker/image_picker.dart';
import 'package:turbodeliveryclient/widgets/custom_loading_overlay.dart';
// Ajoutez cette importation
import 'dart:io'; // Ajoutez cette importation
import 'dart:convert'; // Ajouter cette importation

import '../api/api_client.dart';
import '../routes/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../utils/get_file_path.dart';
import '../widgets/gradient_text.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../services/api_service.dart'; // Ajouter cette importation
import '../repositories/user_repository.dart'; // Ajouter cette importation
import '../utils/snackbar_utils.dart'; // Ajouter cette importation

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _firstNameController;
  late final TextEditingController _birthDateController;
  //late final TextEditingController _residenceController;
  late final TextEditingController _emailController;
//  late final TextEditingController _passwordController;
  late final TextEditingController _cityController;
  late final TextEditingController _countryController;

  bool _isLoading = false;

  File? _profileImage; // Ajoutez cette ligne

  bool _isEditing = false;

  late final UserProvider userProvider;
  late final ApiService apiService = ApiService(UserRepository(ApiClient()));

  @override
  void initState() {
    super.initState();
    userProvider = Provider.of<UserProvider>(context, listen: false);
    _initializeControllers();
  }

  void _initializeControllers() {
    _nameController = TextEditingController(text: userProvider.user?.nom ?? '');
    _firstNameController =
        TextEditingController(text: userProvider.user?.prenoms ?? '');
    _birthDateController =
        TextEditingController(text: userProvider.user?.birthDay ?? '');
    _emailController =
        TextEditingController(text: userProvider.user?.email ?? '');
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: const Text('Compte'),
            actions: [
              if (_isEditing)
                TextButton(
                  onPressed: _saveChanges,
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
                          backgroundColor: AppColors.lightGrey,
                          backgroundImage: _profileImage != null
                              ? FileImage(_profileImage!)
                              : userProvider.user?.avatarUrl != null
                                  ? NetworkImage(
                                      getFilePathCustomer(
                                          userProvider.user?.avatarUrl ?? ''),
                                    )
                                  : null,
                          child: userProvider.user?.avatarUrl == null
                              ? const Icon(
                                  TablerIcons.user,
                                  size: 40,
                                )
                              : null,
                        ),
                        // child: CircleAvatar(
                        //   radius: 60,
                        //   backgroundImage: _profileImage != null
                        //       ? FileImage(_profileImage!)
                        //       : NetworkImage(getFilePathCustomer(
                        //               userProvider.user?.avatarUrl ?? ''))
                        //           as ImageProvider,
                        // ),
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
                _buildTextField(
                    'Date de naissance',
                    _birthDateController.text,
                    _birthDateController,
                    (value) {
                      if (value == null || value.isEmpty) {
                        return 'La date de naissance est requise';
                      }
                      return null;
                    },
                    hintText: 'JJ/MM/AAAA',
                    onTap: () async {
                      // Masquer le clavier
                      FocusScope.of(context).requestFocus(FocusNode());

                      // Afficher le sélecteur de date
                      final DateTime? picked =
                          await showCupertinoModalPopup<DateTime>(
                        context: context,
                        builder: (BuildContext context) {
                          return Container(
                            height: 216,
                            padding: const EdgeInsets.only(top: 6.0),
                            margin: EdgeInsets.only(
                              bottom: MediaQuery.of(context).viewInsets.bottom,
                            ),
                            color: CupertinoColors.systemBackground
                                .resolveFrom(context),
                            child: SafeArea(
                              top: false,
                              child: CupertinoDatePicker(
                                initialDateTime: DateTime.now(),
                                mode: CupertinoDatePickerMode.date,
                                use24hFormat: true,
                                onDateTimeChanged: (DateTime newDate) {
                                  setState(() {
                                    _birthDateController.text =
                                        "${newDate.day.toString().padLeft(2, '0')}/${newDate.month.toString().padLeft(2, '0')}/${newDate.year}";

                                    _isEditing = true;
                                  });
                                },
                              ),
                            ),
                          );
                        },
                      );
                    }),
                _buildTextField(
                    'Adresse mail', _emailController.text, _emailController,
                    (value) {
                  if (value == null || value.isEmpty) {
                    return 'L\'adresse mail est requise';
                  }
                  return null;
                }),
                // _buildTextField(
                //     'Mot de passe', _passwordController.text, _passwordController,
                //     (value) {
                //   if (value == null || value.isEmpty) {
                //     return 'Le mot de passe est requis';
                //   }
                //   return null;
                // }, obscureText: true),
                // _buildTextField('Ville', _cityController.text, _cityController,
                //     (value) {
                //   if (value == null || value.isEmpty) {
                //     return 'La ville est requise';
                //   }
                //   return null;
                // }),
                // _buildTextField('Pays', _countryController.text, _countryController,
                //     (value) {
                //   if (value == null || value.isEmpty) {
                //     return 'Le pays est requis';
                //   }
                //   return null;
                // }),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(String label, String initialValue,
      TextEditingController controller, String? Function(String?)? validator,
      {bool obscureText = false, String? hintText, VoidCallback? onTap}) {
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
              onTap: onTap,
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

  String _formatDate(String date) {
    try {
      if (date.isEmpty) return '';
      if (RegExp(r'^\d{2}/\d{2}/\d{4}$').hasMatch(date)) {
        return date;
      }
      DateTime parsedDate = DateTime.parse(date);
      return "${parsedDate.day.toString().padLeft(2, '0')}/${parsedDate.month.toString().padLeft(2, '0')}/${parsedDate.year}";
    } catch (e) {
      return date;
    }
  }

  Future<void> _saveChanges() async {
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
      final fieldsToValidate = {
        'Nom': _nameController.text,
        'Prénom': _firstNameController.text,
        'Email': _emailController.text,
        'Date de naissance': _birthDateController.text,
      };

      for (var entry in fieldsToValidate.entries) {
        if (entry.value.trim().isEmpty) {
          throw Exception('Le champ ${entry.key} est obligatoire');
        }
      }

      // Préparation des données pour l'API
      Map<String, dynamic> data = {
        'nom': _nameController.text.trim(),
        'prenoms': _firstNameController.text.trim(),
        'birthDay': _formatDate(_birthDateController.text.trim()),
        'email': _emailController.text.trim(),
      };

      // Ajout de l'image si elle est présente
      if (_profileImage != null) {
        data['avatarUrl'] = _profileImage;
      }

      // Appel de la fonction updateProfile de ApiService

      await apiService.updateProfile(data);

      setState(() {
        _isEditing = false;
        _isLoading = false;
      });
      Navigator.of(context).pop();

      if (mounted) {
        SnackBarUtils.showSuccess(
          context: context,
          message: 'Modifications enregistrées avec succès',
        );
      }
    } catch (e) {
      Navigator.of(context).pop();
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        String errorMessage = e.toString().contains('PayloadTooLargeException')
            ? 'L\'image est trop volumineuse. Veuillez choisir une image plus légère.'
            : 'Erreur: ${e.toString()}';

        SnackBarUtils.showError(
          context: context,
          message: errorMessage,
        );
      }
    }
  }
}
