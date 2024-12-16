import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:provider/provider.dart';

import '../api/api_client.dart';
import '../models/cart_item_model.dart';
import '../models/dish_model.dart';
import '../models/restaurant_model.dart';
import '../routes/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../utils/get_file_path.dart';
import '../widgets/gradient_text.dart';
import '../widgets/primary_button.dart';
import '../services/api_service.dart';
import '../repositories/user_repository.dart';
import '../providers/cart_provider.dart';

class RestaurantScreen extends StatefulWidget {
  const RestaurantScreen({super.key, required this.restaurant});
  final RestaurantModel restaurant;

  @override
  State<RestaurantScreen> createState() => _RestaurantScreenState();
}

class _RestaurantScreenState extends State<RestaurantScreen>
    with SingleTickerProviderStateMixin {
  late TabController _foodTabController;
  int _selectedIndex = 0;

  List<CartItemModel> cart = [];

  List<DishModel> foodItems = [];

  List<DishModel> filteredFoodItems = [];

  final List<String> foodCategories = [
    'Tous',
    'Burger',
    'Desserts',
    'Poulet',
    'Boissons',
    'Pizza',
    'Crêpes',
    'Patisserie',
    'Maraiche',
  ];

  final ApiService _apiService = ApiService(UserRepository(ApiClient()));

  @override
  void initState() {
    super.initState();
    _foodTabController =
        TabController(length: foodCategories.length, vsync: this);
    _foodTabController.addListener(() {
      setState(() {
        _selectedIndex = _foodTabController.index;
      });
    });

    filteredFoodItems = foodItems;
    _loadRestaurantDishes();
  }

  Future<void> _loadRestaurantDishes() async {
    try {
      final dishes =
          await _apiService.getFoodByRestaurant(widget.restaurant.id);
      setState(() {
        foodItems = dishes;
        filteredFoodItems = dishes;
      });
    } catch (e) {
      debugPrint('Erreur lors du chargement des plats: $e');
    }
  }

  @override
  void dispose() {
    _foodTabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final logoPath = getFilePathResto(widget.restaurant.logoUrl ?? '');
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
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Stack(
                        children: [
                          SizedBox(
                            height: 400,
                            child: _buildImageGallery(),
                          ),
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: Container(
                              height: 220,
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 40),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(15),
                                color: Colors.white,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    spreadRadius: 1,
                                    blurRadius: 10,
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  CircleAvatar(
                                    radius: 20,
                                    backgroundImage: NetworkImage(logoPath),
                                  ),
                                  GradientText(
                                    widget.restaurant.nomEtablissement,
                                    style:
                                        AppTextStyles.title(fontWeight: "bold"),
                                  ),
                                  _buildRatingRow(),
                                  Text(
                                    '${widget.restaurant.commune}, ${widget.restaurant.localisation}',
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.body(),
                                  ),
                                  Text(
                                    "Ouvert jusqu'à 02:00",
                                    style:
                                        AppTextStyles.body(color: Colors.green),
                                  ),
                                  Text(
                                    "Pizza - Sandwichs - Burger - Poulet - Café - Alcool",
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.body(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            TextField(
                              style: AppTextStyles.body(),
                              decoration: InputDecoration(
                                hintText: "Chercher dans ce restaurant",
                                filled: true,
                                fillColor: AppColors.white,
                                hintStyle: AppTextStyles.body(
                                    color: AppColors.mediumGrey),
                                prefixIcon:
                                    const Icon(TablerIcons.search, size: 25),
                                border: _buildInputBorder(),
                                enabledBorder: _buildInputBorder(),
                                focusedBorder: _buildInputBorder(),
                                disabledBorder: _buildInputBorder(),
                              ),
                              onChanged: (value) {
                                setState(() {
                                  filteredFoodItems = foodItems
                                      .where((dish) => dish.libelle
                                          .toLowerCase()
                                          .contains(value.toLowerCase()))
                                      .toList();
                                });
                              },
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              height: 30,
                              child: TabBar(
                                controller: _foodTabController,
                                tabAlignment: TabAlignment.center,
                                isScrollable: true,
                                dividerHeight: 0,
                                indicatorSize: TabBarIndicatorSize.tab,
                                labelStyle:
                                    AppTextStyles.body(color: AppColors.white),
                                unselectedLabelStyle:
                                    AppTextStyles.body(color: AppColors.black),
                                indicator: BoxDecoration(
                                  gradient: AppColors.linearGradient,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                tabs: foodCategories
                                    .map((label) => Tab(
                                          child: Center(child: Text(label)),
                                        ))
                                    .toList(),
                                padding: EdgeInsets.zero,
                              ),
                            ),
                            const SizedBox(height: 10),
                            // Utiliser SizedBox pour ListView.builder
                            SizedBox(
                              height: MediaQuery.of(context).size.height * 0.7,
                              child: ListView.builder(
                                itemCount: filteredFoodItems.length,
                                itemBuilder: (context, index) {
                                  return GestureDetector(
                                    onTap: () {
                                      debugPrint(
                                          filteredFoodItems[index].toString());
                                      Navigator.pushNamed(
                                          context, AppRoutes.fooddetailscreen,
                                          arguments: filteredFoodItems[index]);
                                    },
                                    child: _buildFoodItem(
                                        filteredFoodItems[index]),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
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
            child: Consumer<CartProvider>(
              builder: (context, cartProvider, child) {
                int itemCount = cartProvider.itemCount;
                return PrimaryButton(
                  icon: TablerIcons.shopping_cart_plus,
                  onPressed: () {
                    Navigator.pushNamed(context, AppRoutes.cartscreen);
                  },
                  text: 'Voir mon panier ($itemCount)',
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  OutlineInputBorder _buildInputBorder() {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: const BorderSide(color: AppColors.lightGrey),
    );
  }

  Widget _buildFoodItem(DishModel item) {
    return Consumer<CartProvider>(
      builder: (context, cartProvider, snapshot) {
        bool isInCart = cartProvider.isInCart(item.id);
        int quantity =
            isInCart ? cartProvider.getItemById(item.id)!.quantity! : 0;
        final imagePath = getFilePathResto(item.imageUrl);

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: SizedBox(
            height: 75,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        imagePath,
                        width: 96,
                        height: 80,
                        fit: BoxFit.cover,
                      ),
                    ),
                    if (item.isNew == true)
                      Positioned(
                        top: 0,
                        left: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: const BoxDecoration(
                            gradient: AppColors.linearGradient,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(10),
                              topRight: Radius.circular(10),
                              bottomRight: Radius.circular(10),
                              bottomLeft: Radius.circular(-10),
                            ),
                          ),
                          child: Text(
                            'NOUVEAUTÉS',
                            style: AppTextStyles.body(
                                color: Colors.white,
                                size: 'text7',
                                fontWeight: 'bold'),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        item.libelle,
                        style: AppTextStyles.body(
                            size: 'text5', fontWeight: 'bold'),
                      ),
                      Row(
                        children: [
                          const Icon(TablerIcons.clock,
                              size: 16, color: Colors.grey),
                          const SizedBox(width: 5),
                          Text(
                            '${item.cookTime} min',
                            style: AppTextStyles.body(color: Colors.grey),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GradientText(
                            "${item.price} F CFA",
                            style: AppTextStyles.body(
                              color: AppColors.primaryRed,
                              fontWeight: 'bold',
                            ),
                          ),
                          if (isInCart)
                            _buildCartControls(item, cartProvider,
                                cartProvider.getItemById(item.id)!)
                          else
                            _buildAddToCartButton(item, cartProvider),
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
    );
  }

  // Ajoutez ces méthodes d'aide pour le panier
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
          _buildCartButton(
            icon: TablerIcons.minus,
            onTap: () async {
              final cartItemUpdate = CartItemModel(
                id: DateTime.now().toString(),
                productId: dish.id,
                quantity: -1,
                itemType: 'FOOD',
                status: 1,
                deleted: false,
                dateCreation: DateTime.now(),
                dateEdition: DateTime.now(),
                productPrice: dish.price,
                totalAmount: dish.price,
                dish: dish,
              );

              try {
                await _apiService.addToCart(cartItemUpdate);
                cartProvider.decrementQuantity(cartItem.id!);
                print('Item ajouté au panier avec succès');
              } catch (e) {
                print('Erreur lors de l\'ajout au panier: $e');
              }
            },
            isAdd: false,
          ),
          Text('${cartItem.quantity}'),
          _buildCartButton(
            icon: TablerIcons.plus,
            onTap: () async {
              final cartItemUpdate = CartItemModel(
                id: DateTime.now().toString(),
                productId: dish.id,
                quantity: 1,
                itemType: 'FOOD',
                status: 1,
                deleted: false,
                dateCreation: DateTime.now(),
                dateEdition: DateTime.now(),
                productPrice: dish.price,
                totalAmount: dish.price,
                dish: dish,
              );

              try {
                await _apiService.addToCart(cartItemUpdate);
                cartProvider.addItem(cartItem);
                print('Item ajouté au panier avec succès');
              } catch (e) {
                print('Erreur lors de l\'ajout au panier: $e');
              }
            },
            isAdd: true,
          ),
        ],
      ),
    );
  }

  Widget _buildAddToCartButton(DishModel item, CartProvider cartProvider) {
    return GestureDetector(
      onTap: () {
        final cartItem = CartItemModel(
          id: DateTime.now().toString(),
          productId: item.id,
          quantity: 1,
          itemType: 'FOOD',
          status: 1,
          deleted: false,
          dateCreation: DateTime.now(),
          dateEdition: DateTime.now(),
          productPrice: item.price,
          totalAmount: item.price,
          dish: item,
        );
        cartProvider.addItem(cartItem);
      },
      child: Container(
        height: 24,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient: AppColors.linearGradient,
        ),
        child: const Center(
          child: Icon(
            TablerIcons.shopping_cart,
            color: AppColors.white,
            size: 15,
          ),
        ),
      ),
    );
  }

  Widget _buildCartButton({
    required IconData icon,
    required VoidCallback onTap,
    required bool isAdd,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isAdd ? AppColors.primaryRed : AppColors.lightGrey,
        ),
        child: Icon(
          icon,
          color: AppColors.white,
          size: 16,
        ),
      ),
    );
  }

  Widget _buildImageGallery() {
    return Stack(
      children: [
        _buildImageContainer(),
        Positioned(
          left: -(MediaQuery.of(context).size.width) + 50,
          child: _buildImageContainer(),
        ),
        Positioned(
          top: 0,
          right: -(MediaQuery.of(context).size.width) + 50,
          child: _buildImageContainer(),
        ),
      ],
    );
  }

  Widget _buildImageContainer() {
    final imagePath = getFilePathResto(widget.restaurant.logoUrl ?? '');
    return Container(
      height: 224,
      width: MediaQuery.of(context).size.width - 60,
      margin: const EdgeInsets.symmetric(horizontal: 30),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        image: DecorationImage(
          image: NetworkImage(imagePath),
          fit: BoxFit.cover,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
          child: Container(
            color: Colors.black.withOpacity(0.1),
          ),
        ),
      ),
    );
  }

  Widget _buildRatingRow() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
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
            size: 15,
          ),
          const SizedBox(width: 4),
          Text(
            //  widget.restaurant.noteMoyenne?.toStringAsFixed(1) ??
            '4.3',
            style: AppTextStyles.body(color: AppColors.white, size: "text7"),
          ),
        ],
      ),
    );
  }
}
