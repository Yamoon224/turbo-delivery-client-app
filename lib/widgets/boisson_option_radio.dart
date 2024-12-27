import 'package:flutter/material.dart';
import 'package:turbodeliveryclient/utils/appcolors.dart';

import '../models/boisson_plat_model.dart';
import '../utils/app_text_styles.dart';

class BoissonOptionRadio extends StatefulWidget {
  const BoissonOptionRadio({
    super.key,
    required this.optionValeurs,
  });

  final List<BoissonPlatModel> optionValeurs;

  @override
  State<BoissonOptionRadio> createState() => _BoissonOptionRadioState();
}

class _BoissonOptionRadioState extends State<BoissonOptionRadio> {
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
          // var cartItem = cart.items.values.firstWhere(
          //   (item) => item.productId == food.id,
          //   orElse: () => CartItemModel(
          //     id: DateTime.now().toString(),
          //     productId: food.id,
          //     quantity: 1,
          //     itemType: 'FOOD',
          //     status: 1,
          //     deleted: false,
          //     dateCreation: DateTime.now(),
          //     dateEdition: DateTime.now(),
          //     productPrice: food.price,
          //     totalAmount: food.price,
          //     dish: food,
          //   ),
          // );
          // cartItem = cartItem.copyWith(
          //   drinkId: cart.items.values.any((item) => item.drinkId == drink.id)
          //       ? null
          //       : drink.id,
          // );
          // cart.addItem(cartItem);
          // await _apiService.addToCart(cartItem);
          // HapticFeedback.lightImpact();
        },
      );
    }).toList());
  }
}
