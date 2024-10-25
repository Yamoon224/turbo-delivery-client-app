import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import '../routes/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/gradient_text.dart';
import '../widgets/primary_button.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  int quantity = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon panier'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GradientText(
              'La commande',
              style: AppTextStyles.body(size: "text4", fontWeight: "bold"),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  'Vous avez 1 article chez',
                  style: AppTextStyles.body(),
                ),
                GradientText(
                  ' Agha',
                  style: AppTextStyles.body(fontWeight: "bold"),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 80,
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.asset(
                      'assets/images/food4.png',
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Double Burger au fromage',
                          style: AppTextStyles.body(
                              fontWeight: "bold", size: "text4"),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            GradientText(
                              '8 500 F CFA',
                              style: AppTextStyles.body(size: "text4"),
                            ),
                            Container(
                              height: 32,
                              width: 100,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              decoration: BoxDecoration(
                                color: AppColors.lightGrey.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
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
                                        setState(() {
                                          if (quantity > 1) quantity--;
                                        });
                                      },
                                    ),
                                  ),
                                  Text('$quantity'),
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
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            PrimaryButton(
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.caissescreen);
              },
              text: 'A la caisse',
            ),
          ],
        ),
      ),
    );
  }
}
