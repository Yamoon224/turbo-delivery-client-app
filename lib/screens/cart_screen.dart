import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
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
  // État local à l'écran
  bool isLoading = false;
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon panier'),
      ),
      body: Consumer<CartProvider>(
        builder: (context, cart, child) {
          if (isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (cart.items.isEmpty) {
            return const Center(
              child: Text('Votre panier est vide'),
            );
          }

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () {
                    setState(() {
                      isExpanded = !isExpanded;
                    });
                  },
                  child: GradientText(
                    'La commande',
                    style:
                        AppTextStyles.body(size: "text4", fontWeight: "bold"),
                  ),
                ),
                if (isExpanded) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        'Vous avez ${cart.itemCount} article${cart.itemCount > 1 ? 's' : ''} chez',
                        style: AppTextStyles.body(),
                      ),
                      GradientText(
                        ' Agha',
                        style: AppTextStyles.body(fontWeight: "bold"),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.builder(
                    itemCount: cart.items.length,
                    itemBuilder: (context, index) {
                      final item = cart.items.values.elementAt(index);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: SizedBox(
                          height: 80,
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(15),
                               /* child: Image.asset(
                                  item.image,
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                ),*/
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '',
                                      //item.name,
                                      style: AppTextStyles.body(
                                          fontWeight: "bold", size: "text4"),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        GradientText(
                                          '0',
                                          //'${item.price.toStringAsFixed(0)} F CFA',
                                          style:
                                              AppTextStyles.body(size: "text4"),
                                        ),
                                        Container(
                                          height: 32,
                                          width: 100,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10),
                                          decoration: BoxDecoration(
                                            color: AppColors.lightGrey
                                                .withOpacity(0.3),
                                            borderRadius:
                                                BorderRadius.circular(15),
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
                                                  child: const Icon(
                                                      TablerIcons.minus,
                                                      size: 15,
                                                      color: AppColors.white),
                                                 /* onTap: () {
                                                    cart.decrementQuantity(
                                                        item.id);
                                                  },*/
                                                ),
                                              ),
                                              Text('${item.quantity}'),
                                              Container(
                                                height: 20,
                                                width: 20,
                                                decoration: const BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  gradient:
                                                      AppColors.linearGradient,
                                                ),
                                                child: GestureDetector(
                                                  child: const Icon(
                                                      TablerIcons.plus,
                                                      size: 15,
                                                      color: AppColors.white),
                                                  onTap: () {
                                                    cart.addItem(item);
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
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total:',
                      style:
                          AppTextStyles.body(size: "text4", fontWeight: "bold"),
                    ),
                    GradientText(
                      '${cart.totalAmount.toStringAsFixed(0)} F CFA',
                      style: AppTextStyles.body(size: "text4"),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                PrimaryButton(
                  onPressed: () async {
                    setState(() {
                      isLoading = true;
                    });

                    // Simuler un chargement
                    await Future.delayed(const Duration(seconds: 1));

                    setState(() {
                      isLoading = false;
                    });

                    if (!mounted) return;
                    Navigator.pushNamed(context, AppRoutes.caissescreen);
                  },
                  text: 'À la caisse',
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
