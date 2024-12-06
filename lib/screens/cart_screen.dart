import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import '../models/cart_item_model.dart';
import '../models/dish_model.dart';
import '../providers/cart_provider.dart';
import '../routes/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../utils/get_file_path.dart';
import '../widgets/gradient_text.dart';
import '../widgets/primary_button.dart';
import '../api/api_client.dart';
import '../services/api_service.dart';
import '../repositories/user_repository.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool isExpanded = false;
  final _apiService = ApiService(UserRepository(ApiClient()));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCart();
    });
  }

  Future<void> _loadCart() async {
    await Provider.of<CartProvider>(context, listen: false)
        .loadCartFromServer();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon panier'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadCart,
          ),
        ],
      ),
      body: Consumer<CartProvider>(
        builder: (context, cart, child) {
          if (cart.isLoading) {
            return _buildShimmerLoading();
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

                      final imageUrl =
                          getFilePathResto(item.dish?.imageUrl ?? '');
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: SizedBox(
                          height: 80,
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(15),
                                child: Image.network(
                                  imageUrl,
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return const Center(
                                        child: Icon(TablerIcons.error_404));
                                  },
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.dish?.libelle ?? 'Plat inconnu',
                                      style: AppTextStyles.body(
                                          fontWeight: "bold", size: "text4"),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        GradientText(
                                          '${item.productPrice?.toStringAsFixed(0)} F CFA',
                                          style:
                                              AppTextStyles.body(size: "text4"),
                                        ),
                                        _buildCartControls(
                                            item.dish!, cart, item),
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

  Widget _buildShimmerLoading() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Container(
              width: 120,
              height: 24,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: 3, // Nombre d'éléments de placeholder
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Shimmer.fromColors(
                    baseColor: Colors.grey[300]!,
                    highlightColor: Colors.grey[100]!,
                    child: Row(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: double.infinity,
                                height: 20,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                width: 100,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(4),
                                ),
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
        ],
      ),
    );
  }

  Widget _buildCartControls(
      DishModel dish, CartProvider cartProvider, CartItemModel cartItem) {
    return Container(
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
              onTap: () async {
                HapticFeedback.lightImpact();

                try {
                  await _apiService.updateCart(cartItem.id!);
                  cartProvider.decrementQuantity(cartItem.id!);
                } catch (e) {
                  debugPrint('Erreur lors de la mise à jour du panier: $e');
                }
              },
            ),
          ),
          Text('${cartItem.quantity}'),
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
                final cartItemUpdate = CartItemModel(
                  id: cartItem.id,
                  productId: dish.id,
                  quantity: 1,
                  itemType: 'FOOD',
                  status: 1,
                  deleted: false,
                  dateCreation: cartItem.dateCreation,
                  dateEdition: DateTime.now(),
                  productPrice: dish.price,
                  totalAmount: dish.price * (cartItem.quantity! + 1),
                  dish: dish,
                );

                try {
                  await _apiService.addToCart(cartItemUpdate);
                  cartProvider.addItem(cartItemUpdate);
                } catch (e) {
                  print('Erreur lors de la mise à jour du panier: $e');
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class CartItemWidget extends StatelessWidget {
  const CartItemWidget({super.key, required this.item});
  final CartItemModel item;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Image.network(item.dish?.imageUrl ?? ''),
      title: Text(item.dish?.libelle ?? 'Plat inconnu'),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${item.quantity} x ${item.productPrice} FCFA'),
          Text('Temps de préparation: ${item.dish?.cookTime ?? "N/A"}'),
        ],
      ),
      trailing: Text('${item.totalAmount} FCFA'),
    );
  }
}
