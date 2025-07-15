import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:turbodeliveryclient/repositories/user_repository.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:permission_handler/permission_handler.dart';

import '../api/api_client.dart';
import '../models/recipient_model.dart';
import '../services/api_service.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/gradient_text.dart';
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
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String phoneNumber = '';
  final ApiService apiService = ApiService(UserRepository(ApiClient()));
  List<RecipientModel> _savedRecipients = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSavedRecipients();
  }

  Future<void> _loadSavedRecipients() async {
    try {
      final recipients = await apiService.getRecipients();
      setState(() {
        _savedRecipients = recipients;
        _isLoading = false;
      });
    } catch (e) {
      print(e);
      setState(() => _isLoading = false);
    }
  }

  void _showSavedRecipientsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: GradientText(
          "Destinataires enregistrés",
          style: AppTextStyles.body(fontWeight: "bold", size: "text5"),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: _savedRecipients.length,
                  itemBuilder: (context, index) {
                    final recipient = _savedRecipients[index];
                    final formattedNumber = recipient.phoneNumber
                            ?.replaceAll(RegExp(r'[^\d]'), '') ??
                        '';
                    final last10Digits = formattedNumber.length > 10
                        ? formattedNumber.substring(formattedNumber.length - 10)
                        : formattedNumber;

                    return ListTile(
                      title: Text(recipient.name ?? '',
                          style: AppTextStyles.body(size: "text5")),
                      subtitle: Text(last10Digits, style: AppTextStyles.body()),
                      onTap: () {
                        setState(() {
                          _nameController.text = recipient.name ?? '';
                          _phoneController.text = last10Digits.replaceAllMapped(
                              RegExp(r'(\d{2})(\d{2})(\d{2})(\d{4})'),
                              (Match m) => '${m[1]} ${m[2]} ${m[3]} ${m[4]}');
                          phoneNumber = last10Digits;
                        });
                        Navigator.pop(context);
                        Navigator.pop(context, recipient);
                      },
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: GradientText("Fermer",
                style: AppTextStyles.body(size: "text5")),
          ),
        ],
      ),
    );
  }

  Future<void> _pickContact() async {
    try {
      final status = await Permission.contacts.status;

      if (!status.isGranted) {
        final result = await Permission.contacts.request();
        if (!result.isGranted) {
          _showPermissionDialog();
          return;
        }
      }

      final contact = await FlutterContacts.openExternalPick();
      if (contact != null) {
        final fullContact = await FlutterContacts.getContact(contact.id);
        if (fullContact?.phones.isNotEmpty ?? false) {
          _updatePhoneNumber(fullContact!.phones.first.number);
        }
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar();
      }
    }
  }

  void _updatePhoneNumber(String number) {
    number = number.replaceAll(RegExp(r'[^\d]'), '');

    if (number.length > 10) {
      number = number.substring(number.length - 10);
    }

    setState(() {
      if (number.length == 10) {
        _phoneController.text = number;
        phoneNumber = number;
      } else {
        _showInvalidNumberSnackBar();
      }
    });
  }

  void _showPermissionDialog() {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text("Permission requise"),
        content: const Text(
          "Pour sélectionner un contact, l'application a besoin d'accéder à vos contacts. "
          "Veuillez autoriser l'accès dans les paramètres de votre appareil.",
        ),
        actions: [
          TextButton(
            child: const Text("Annuler"),
            onPressed: () => Navigator.of(context).pop(),
          ),
          TextButton(
            child: const Text("Ouvrir les paramètres"),
            onPressed: () {
              Navigator.of(context).pop();
              openAppSettings();
            },
          ),
        ],
      ),
    );
  }

  void _showErrorSnackBar() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Impossible d'accéder aux contacts. Veuillez réessayer."),
      ),
    );
  }

  void _showInvalidNumberSnackBar() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
            "Le numéro sélectionné n'est pas valide. Veuillez entrer un numéro à 10 chiffres."),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Envoyer à une tierce personne"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_savedRecipients.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: ShaderMask(
                    shaderCallback: (bounds) =>
                        AppColors.linearGradient.createShader(bounds),
                    child: OutlinedButton.icon(
                      onPressed: _showSavedRecipientsDialog,
                      icon: ShaderMask(
                        shaderCallback: (bounds) =>
                            AppColors.linearGradient.createShader(bounds),
                        child: const Icon(TablerIcons.users),
                      ),
                      label: GradientText(
                          "Sélectionner un destinataire enregistré",
                          style: AppTextStyles.body()),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.white),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        padding: const EdgeInsets.symmetric(
                            vertical: 12, horizontal: 16),
                      ),
                    ),
                  ),
                ),
              _buildTextField(
                'Nom du destinataire',
                _nameController,
                const Icon(
                  TablerIcons.user,
                  color: AppColors.mediumGrey,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer un nom';
                  }
                  return null;
                },
              ),
              InternationalPhoneNumberInput(
                textFieldController: _phoneController,
                onInputChanged: (PhoneNumber number) {
                  setState(() {
                    phoneNumber =
                        number.phoneNumber?.replaceAll(RegExp(r'\D'), '') ?? '';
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
                  hintText: "Numéro de téléphone",
                  filled: true,
                  suffixIcon: GestureDetector(
                    onTap: _pickContact,
                    child: Container(
                      margin: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        gradient: AppColors.linearGradient,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(TablerIcons.address_book,
                          size: 20, color: AppColors.white),
                    ),
                  ),
                  fillColor: AppColors.textFieldColor,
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
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                  hintStyle: AppTextStyles.body(color: AppColors.mediumGrey),
                  errorText: _phoneController.text.isEmpty
                      ? 'Veuillez entrer un numéro de téléphone'
                      : null,
                ),
              ),
              const Spacer(),
              PrimaryButton(
                onPressed: () async {
                  if (_formKey.currentState?.validate() ?? false) {
                    final result = RecipientModel(
                      name: _nameController.text,
                      phoneNumber: phoneNumber,
                    );
                    if (!_savedRecipients
                        .any((r) => r.phoneNumber == phoneNumber)) {
                      try {
                        final response = await apiService.addRecipient(result);
                        Navigator.pop(context, response);
                      } catch (e) {
                        print(e);
                      }
                    } else {
                      Navigator.pop(context, result);
                    }
                  }
                },
                text: "Continuer",
              ),
            ],
          ),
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
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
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
          validator: validator,
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
