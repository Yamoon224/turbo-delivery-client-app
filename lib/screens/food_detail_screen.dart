import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:flutter/services.dart';

import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/gradient_text.dart';
import '../widgets/primary_button.dart';

class FoodDetailScreen extends StatefulWidget {
  final Map<String, dynamic> food;
  const FoodDetailScreen({super.key, required this.food});

  @override
  State<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends State<FoodDetailScreen> {
  int quantity = 1;
  List<Map<String, String>> drinks = [
    {
      'name': 'Coca-Cola',
      'price': '700 F CFA',
      'image': 'assets/images/coca.png'
    },
    {'name': 'Pepsi', 'price': '700 F CFA', 'image': 'assets/images/pepsi.png'},
  ];

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            actions: [
              IconButton(
                onPressed: () {},
                icon: const Icon(TablerIcons.upload),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(TablerIcons.heart),
              ),
            ],
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    height: 250,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      image: DecorationImage(
                        image: AssetImage(widget.food['image']),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.food['name'],
                        style: AppTextStyles.body(
                            size: "text2", fontWeight: "bold"),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              GradientText(
                                widget.food['price'],
                                style: AppTextStyles.body(
                                    size: "text4", fontWeight: "bold"),
                              ),
                              const SizedBox(width: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 5, vertical: 5),
                                decoration: BoxDecoration(
                                  gradient: AppColors.linearGradient,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      TablerIcons.star_filled,
                                      color: AppColors.white,
                                      size: 10,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      widget.food['rating']?.toString() ??
                                          '4.8',
                                      style: AppTextStyles.body(
                                          color: AppColors.white,
                                          size: "text7"),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          Container(
                            height: 32,
                            width: 100,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: AppColors.lightGrey.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  height: 20,
                                  width: 20,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.lightGrey,
                                  ),
                                  child: GestureDetector(
                                    child: const Icon(TablerIcons.minus,
                                        size: 15, color: AppColors.white),
                                    onTap: () {
                                      HapticFeedback.lightImpact();
                                      setState(() {
                                        if (quantity > 1) quantity--;
                                      });
                                    },
                                  ),
                                ),
                                Text('$quantity',
                                    style: AppTextStyles.body(size: "text7")),
                                Container(
                                  height: 20,
                                  width: 20,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: AppColors.linearGradient,
                                  ),
                                  child: GestureDetector(
                                    child: const Icon(TablerIcons.plus,
                                        size: 15, color: AppColors.white),
                                    onTap: () {
                                      HapticFeedback.lightImpact();
                                      setState(() {
                                        quantity++;
                                      });
                                    },
                                  ),
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Viande de boeuf, fromage, tomate, oignon, salade, mayonnaise',
                        style: AppTextStyles.body(color: AppColors.mediumGrey),
                      ),
                      const SizedBox(height: 20),
                      GradientText(
                        'Ajouter une boisson',
                        style: AppTextStyles.body(
                            fontWeight: 'bold', size: 'text4'),
                      ),
                      const SizedBox(height: 10),
                      Column(
                        children: drinks.map((drink) {
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Image.asset(drink['image']!,
                                width: 50, height: 50),
                            title: Text(drink['name']!,
                                style: AppTextStyles.body(size: 'text5')),
                            subtitle: Text(drink['price']!,
                                style: AppTextStyles.body()),
                            trailing: IconButton(
                              icon: Container(
                                height: 20,
                                width: 20,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: AppColors.linearGradient,
                                ),
                                child: const Icon(TablerIcons.plus,
                                    size: 15, color: AppColors.white),
                              ),
                              onPressed: () {
                                HapticFeedback.lightImpact();
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.white.withOpacity(0.5),
                  spreadRadius: 1,
                  blurRadius: 10,
                ),
              ],
            ),
            child: PrimaryButton(
              icon: TablerIcons.shopping_cart_plus,
              onPressed: () {
                HapticFeedback.lightImpact();
              },
              text: 'Ajouter au panier',
            ),
          ),
        ),
      ],
    );
  }
}
