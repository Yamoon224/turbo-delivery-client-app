import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../api/api_client.dart';
import '../models/dish_model.dart';
import '../repositories/user_repository.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../utils/get_file_path.dart';
import '../widgets/gradient_text.dart';
import '../widgets/primary_button.dart';
import '../providers/cart_provider.dart';
import '../models/cart_item_model.dart';
import '../services/api_service.dart';

class FoodDetailScreen extends StatefulWidget {
  final DishModel food;
  const FoodDetailScreen({super.key, required this.food});

  @override
  State<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends State<FoodDetailScreen> {
  late CartProvider cartProvider;
  final ApiService _apiService = ApiService(UserRepository(ApiClient()));

  final List<Map<String, String>> drinks = [
    {
      'name': 'Coca-Cola',
      'price': '700 F CFA',
      'image': 'assets/images/coca.png'
    },
    {'name': 'Pepsi', 'price': '700 F CFA', 'image': 'assets/images/pepsi.png'},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      cartProvider = Provider.of<CartProvider>(context, listen: false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final imagePath = getFilePathResto(widget.food.imageUrl);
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
                        image: NetworkImage(imagePath),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.food.libelle,
                        style: AppTextStyles.body(
                            size: "text2", fontWeight: "bold"),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              GradientText(
                                '${widget.food.price} F CFA',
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
                                      //  widget.food.rating?.toString() ??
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
                            child: Consumer<CartProvider>(
                              builder: (context, cart, child) {
                                final cartItem = cart.items.values.firstWhere(
                                  (item) => item.productId == widget.food.id,
                                  orElse: () => CartItemModel(
                                    id: DateTime.now().toString(),
                                    productId: widget.food.id,
                                    quantity: 0,
                                    itemType: 'FOOD',
                                    status: 1,
                                    deleted: false,
                                    dateCreation: DateTime.now(),
                                    dateEdition: DateTime.now(),
                                    productPrice: widget.food.price,
                                    totalAmount: widget.food.price,
                                    dish: widget.food,
                                  ),
                                );

                                return Row(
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
                                        onTap: () async {
                                          HapticFeedback.lightImpact();
                                          if (cartItem.quantity! > 0) {
                                            final updatedCartItem =
                                                CartItemModel(
                                              id: cartItem.id,
                                              productId: widget.food.id,
                                              quantity: 1,
                                              itemType: 'FOOD',
                                              status: 1,
                                              deleted: false,
                                              dateCreation: DateTime.now(),
                                              dateEdition: DateTime.now(),
                                              productPrice: widget.food.price,
                                              totalAmount: widget.food.price,
                                              dish: widget.food,
                                            );

                                            try {
                                              await _apiService
                                                  .addToCart(updatedCartItem);
                                              cartProvider.decrementQuantity(
                                                  cartItem.id!);
                                            } catch (e) {
                                              debugPrint(
                                                  'Erreur lors de la mise à jour du panier: $e');
                                            }
                                          }
                                        },
                                      ),
                                    ),
                                    Text('${cartItem.quantity}',
                                        style:
                                            AppTextStyles.body(size: "text7")),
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
                                        onTap: () async {
                                          HapticFeedback.lightImpact();
                                          final updatedCartItem = CartItemModel(
                                            id: cartItem.id,
                                            productId: widget.food.id,
                                            quantity: 1,
                                            itemType: 'FOOD',
                                            status: 1,
                                            deleted: false,
                                            dateCreation: DateTime.now(),
                                            dateEdition: DateTime.now(),
                                            productPrice: widget.food.price,
                                            totalAmount: widget.food.price,
                                            dish: widget.food,
                                          );

                                          try {
                                            await _apiService
                                                .addToCart(updatedCartItem);
                                            cartProvider.addItem(cartItem);
                                          } catch (e) {
                                            debugPrint(
                                                'Erreur lors de la mise à jour du panier: $e');
                                          }
                                        },
                                      ),
                                    ),
                                  ],
                                );
                              },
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
