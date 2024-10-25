import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import '../routes/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/primary_button.dart';

class ProfilCreation extends StatefulWidget {
  const ProfilCreation({super.key});

  @override
  State<ProfilCreation> createState() => _ProfilCreationState();
}

class _ProfilCreationState extends State<ProfilCreation> {
  DateTime _selectedDate = DateTime.now();

  String? _selectedSexe;
  int _selectedDay = DateTime.now().day;
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _villeController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Creation'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              _buildDropdownField(
                  'Sexe', _selectedSexe, ['Masculin', 'Féminin']),
              _buildTextField('Nom', 'Nom', _nomController),
              _buildTextField('Prénom', 'Prénom', _prenomController),
              _buildDatePicker('Date de naissance'),
              _buildTextField('Adresse mail', 'Email', _emailController),
              const SizedBox(height: 20),
              PrimaryButton(
                text: 'Créer votre compte',
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.passwordsetscreen);
                },
              ),
            ],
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
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: value,
                    isExpanded: true,
                    icon: const Icon(TablerIcons.chevron_down),
                    style: AppTextStyles.body(),
                    hint: Text("Choisis un type", style: AppTextStyles.body()),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedSexe = newValue;
                      });
                    },
                    borderRadius: BorderRadius.circular(15),
                    items: items.map<DropdownMenuItem<String>>((String value) {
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
      String label, String hintText, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.body()),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          style: AppTextStyles.body(),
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
            contentPadding:
                const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
