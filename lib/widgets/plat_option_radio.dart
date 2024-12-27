import 'package:flutter/material.dart';
import 'package:turbodeliveryclient/models/option_valeur_model.dart';
import 'package:turbodeliveryclient/utils/appcolors.dart';

import '../utils/app_text_styles.dart';

class PlatOptonRatio extends StatefulWidget {
  const PlatOptonRatio({
    super.key,
    required this.optionValeurs,
  });

  final List<OptionValeurModel> optionValeurs;

  @override
  State<PlatOptonRatio> createState() => _PlatOptonRatioState();
}

class _PlatOptonRatioState extends State<PlatOptonRatio> {
  String? _selectedOption = "";

  @override
  Widget build(BuildContext context) {
    return Column(
        children: widget.optionValeurs.map((optionvalue) {
      return RadioListTile<String>(
        activeColor: AppColors.primaryRed,
        contentPadding: EdgeInsets.zero,
        title:
            Text(optionvalue.valeur, style: AppTextStyles.body(size: 'text5')),
        subtitle: Text('${optionvalue.prixSup.toString()} F CFA',
            style: AppTextStyles.body()),
        value: optionvalue.id,
        groupValue: _selectedOption,
        onChanged: (value) {
          setState(() {
            _selectedOption = value;
          });
        },
      );
    }).toList());
  }
}
