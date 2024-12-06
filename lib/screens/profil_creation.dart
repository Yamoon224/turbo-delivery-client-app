import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:provider/provider.dart';

import '../api/api_client.dart';
import '../providers/user_provider.dart';
import '../routes/app_routes.dart';
import '../services/api_service.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/custom_loading_overlay.dart';
import '../widgets/primary_button.dart';
import '../repositories/user_repository.dart';

class ProfilCreation extends StatefulWidget {
  const ProfilCreation({super.key});

  @override
  State<ProfilCreation> createState() => _ProfilCreationState();
}

class _ProfilCreationState extends State<ProfilCreation> {
  final _formKey = GlobalKey<FormState>();

  DateTime _selectedDate = DateTime.now();

  String? _selectedSexe;
  int _selectedDay = DateTime.now().day;
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  List<String> _genres = [];
  bool _isLoading = true;
  final ApiService _apiService = ApiService(UserRepository(ApiClient()));
  final UserProvider _userProvider = UserProvider();

  @override
  void initState() {
    super.initState();
    _loadGenres();
  }

  Future<void> _loadGenres() async {
    try {
      final genres = await _apiService.listGender();
      setState(() {
        _genres = genres;
        _isLoading = false;
      });
    } catch (e) {
      print('Erreur lors du chargement des genres: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  String _getMonthName(int month) {
    const monthNames = [
      'Janvier',
      'Février',
      'Mars',
      'Avril',
      'Mai',
      'Juin',
      'Juillet',
      'Août',
      'Septembre',
      'Octobre',
      'Novembre',
      'Décembre'
    ];
    return monthNames[month - 1];
  }

  void _updateSelectedDate() {
    _selectedDate = DateTime(_selectedYear, _selectedMonth, _selectedDay);
  }

  void _createAccount() async {
    if (_formKey.currentState?.validate() ?? false) {
      // Validation supplémentaire pour le genre
      if (_selectedSexe == null || _selectedSexe!.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            animation: CurvedAnimation(
              parent: const AlwaysStoppedAnimation(1),
              curve: Curves.elasticOut,
            ),
            duration: const Duration(seconds: 3),
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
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
                  'Veuillez sélectionner votre genre',
                  style: AppTextStyles.body(color: AppColors.white),
                ),
              ],
            ),
          ),
        );
        return;
      }

      // Validation de la date de naissance
      if (_selectedDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            animation: CurvedAnimation(
              parent: const AlwaysStoppedAnimation(1),
              curve: Curves.elasticOut,
            ),
            duration: const Duration(seconds: 3),
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            behavior: SnackBarBehavior.floating,
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            content: Text(
              'Veuillez sélectionner votre date de naissance',
              style: AppTextStyles.body(color: AppColors.white),
            ),
          ),
        );
        return;
      }

      String formattedDate =
          "${_selectedDay.toString().padLeft(2, '0')}/${_selectedMonth.toString().padLeft(2, '0')}/$_selectedYear";
      try {
        // Vérification finale que tous les champs sont remplis
        final userData = {
          "phoneNumber": Provider.of<UserProvider>(context, listen: false)
              .user
              ?.phoneNumber,
          'gender': _selectedSexe,
          'nom': _nomController.text,
          'prenoms': _prenomController.text,
          'birthDay': formattedDate,
          'email': _emailController.text,
        };
        print("cjouuuuuu");
        print(userData);

        // Vérification que toutes les valeurs sont non nulles et non vides
        if (userData.values
            .any((value) => value == null || value.toString().isEmpty)) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              animation: CurvedAnimation(
                parent: const AlwaysStoppedAnimation(1),
                curve: Curves.elasticOut,
              ),
              duration: const Duration(seconds: 3),
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              behavior: SnackBarBehavior.floating,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              content: Text(
                'Veuillez remplir tous les champs',
                style: AppTextStyles.body(color: AppColors.white),
              ),
            ),
          );
          return;
        }

        // Afficher le loading
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Dialog(
            child: CustomLoadingOverlay(),
          ),
        );

        // Appel API
        await _apiService.createUser(userData);

        Navigator.of(context).pop(); // Fermer le loading

        // Redirection
        Navigator.pushNamed(context, AppRoutes.passwordsetscreen);
      } catch (e) {
        print(e);
        Navigator.of(context).pop(); // Fermer le loading

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            animation: CurvedAnimation(
              parent: const AlwaysStoppedAnimation(1),
              curve: Curves.elasticOut,
            ),
            duration: const Duration(seconds: 3),
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            behavior: SnackBarBehavior.floating,
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            content: Text(
              'Erreur: ${e.toString()}',
              style: AppTextStyles.body(color: AppColors.white),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    return Scaffold(
      appBar: AppBar(
        title: Text('Profil ${userProvider.user?.phoneNumber}'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                _buildDropdownField('Sexe', _selectedSexe, _genres),
                _buildTextField('Nom', 'Nom', _nomController,
                    validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer votre nom';
                  }
                  return null;
                }),
                _buildTextField('Prénoms', 'Prénoms', _prenomController,
                    validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer votre prénom';
                  }
                  return null;
                }),
                _buildDatePicker('Date de naissance'),
                _buildTextField('Adresse mail', 'Email', _emailController,
                    validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer votre email';
                  }
                  if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                      .hasMatch(value)) {
                    return 'Veuillez entrer un email valide';
                  }
                  return null;
                }),
                const SizedBox(height: 20),
                PrimaryButton(
                  text: 'Créer votre compte',
                  onPressed: _createAccount,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownField(String label, String? value, List<String> items) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              flex: 1,
              child: Text(label, style: AppTextStyles.body()),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 7,
              child: Container(
                height: 50,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.textFieldColor,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: value,
                          isExpanded: true,
                          icon: const Icon(TablerIcons.chevron_down),
                          style: AppTextStyles.body(),
                          hint: Text("Sélectionnez votre genre",
                              style: AppTextStyles.body()),
                          onChanged: (String? newValue) {
                            setState(() {
                              _selectedSexe = newValue;
                            });
                          },
                          borderRadius: BorderRadius.circular(15),
                          items: items
                              .map<DropdownMenuItem<String>>((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value, style: AppTextStyles.body()),
                            );
                          }).toList(),
                          dropdownColor: Colors.white,
                          menuMaxHeight: 300,
                        ),
                      ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildDatePicker(String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.body()),
        const SizedBox(height: 15),
        Container(
          height: 115,
          color: Colors.white,
          child: Column(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 130,
                        margin: const EdgeInsets.symmetric(horizontal: 15),
                        decoration: BoxDecoration(
                          color: AppColors.textFieldColor,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: CupertinoPicker(
                          scrollController: FixedExtentScrollController(
                            initialItem: _selectedDay - 1,
                          ),
                          selectionOverlay: Container(),
                          itemExtent: 32,
                          onSelectedItemChanged: (int index) {
                            setState(() {
                              _selectedDay = index + 1;
                              _updateSelectedDate();
                            });
                          },
                          children: List<Widget>.generate(31, (int index) {
                            return Center(
                                child: Text('${index + 1}',
                                    style: AppTextStyles.body()));
                          }),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 130,
                        margin: const EdgeInsets.symmetric(horizontal: 15),
                        decoration: BoxDecoration(
                          color: AppColors.textFieldColor,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: CupertinoPicker(
                          scrollController: FixedExtentScrollController(
                            initialItem: _selectedMonth - 1,
                          ),
                          selectionOverlay: Container(),
                          itemExtent: 32,
                          onSelectedItemChanged: (int index) {
                            setState(() {
                              _selectedMonth = index + 1;
                              _updateSelectedDate();
                            });
                          },
                          children: List<Widget>.generate(12, (int index) {
                            return Center(
                                child: Text(_getMonthName(index + 1),
                                    style: AppTextStyles.body()));
                          }),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 130,
                        margin: const EdgeInsets.symmetric(horizontal: 15),
                        decoration: BoxDecoration(
                          color: AppColors.textFieldColor,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: CupertinoPicker(
                          scrollController: FixedExtentScrollController(
                            initialItem: DateTime.now().year - _selectedYear,
                          ),
                          selectionOverlay: Container(),
                          itemExtent: 32,
                          onSelectedItemChanged: (int index) {
                            setState(() {
                              _selectedYear = DateTime.now().year - index;
                              _updateSelectedDate();
                            });
                          },
                          children: List<Widget>.generate(100, (int index) {
                            return Center(
                                child: Text('${DateTime.now().year - index}',
                                    style: AppTextStyles.body()));
                          }),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildTextField(
      String label, String hintText, TextEditingController controller,
      {String? Function(String?)? validator}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.body()),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          style: AppTextStyles.body(),
          validator: validator,
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: AppTextStyles.body(color: Colors.grey[500]!),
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
            errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: Colors.red)),
            focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: Colors.red)),
            contentPadding:
                const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
