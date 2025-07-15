import 'package:flutter/material.dart';
import 'package:turbodeliveryclient/utils/appcolors.dart';

import '../models/accompagnement_model.dart';
import '../utils/app_text_styles.dart';

class AccompagnementOptonRatio extends StatefulWidget {
  const AccompagnementOptonRatio({
    super.key,
    required this.optionValeurs,
  });

  final List<AccompagnementModel> optionValeurs;

  @override
  State<AccompagnementOptonRatio> createState() =>
      _AccompagnementOptonRatioState();
}

class _AccompagnementOptonRatioState extends State<AccompagnementOptonRatio> {
  String? _selectedOption = "";

  @override
  Widget build(BuildContext context) {
    return Column(
        children: widget.optionValeurs.map((optionvalue) {
      return RadioListTile<String>(
        activeColor: AppColors.primaryRed,
        contentPadding: EdgeInsets.zero,
        title:
            Text(optionvalue.libelle, style: AppTextStyles.body(size: 'text5')),
        subtitle: Text('${optionvalue.price.toInt().toString()} F CFA',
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
