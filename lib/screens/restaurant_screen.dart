import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import '../api/api_client.dart';
import '../models/cart_item_model.dart';
import '../models/dish_model.dart';
import '../models/restaurant_model.dart';
import '../providers/cart_provider.dart';
import '../providers/favorite_provider.dart';
import '../routes/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../services/api_service.dart';
import '../repositories/user_repository.dart';
import '../utils/get_file_path.dart';
import '../widgets/gradient_text.dart';
import '../widgets/primary_button.dart';

class RestaurantScreen extends StatefulWidget {
  final RestaurantModel restaurant;

  const RestaurantScreen({Key? key, required this.restaurant})
      : super(key: key);

  @override
  State<RestaurantScreen> createState() => _RestaurantScreenState();
}

class _RestaurantScreenState extends State<RestaurantScreen>
    with SingleTickerProviderStateMixin {
  late TabController _foodTabController;
  int _selectedIndex = 0;

  List<DishModel> foodItems = [];
  List<DishModel> filteredFoodItems = [];
  List<String> foodCategories = [];
  List<DishModel> filteredDishes = [];
  bool _isLoading = false;
  String? _error;

  final ApiService _apiService = ApiService(UserRepository(ApiClient()));

  @override
  void initState() {
    super.initState();
    Provider.of<FavoriteProvider>(context, listen: false)
        .loadFavorites(context);
    _loadRestaurantDishes();
    _loadDishTypes();
  }

  @override
  void dispose() {
    _foodTabController.dispose();
    super.dispose();
  }

  Future<void> _loadRestaurantDishes() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final dishes =
          await _apiService.getFoodByRestaurant(widget.restaurant.id);
      setState(() {
        foodItems = dishes;
        filteredFoodItems = dishes;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _loadDishTypes() async {
    try {
      final dishes =
          await _apiService.getFoodByRestaurant(widget.restaurant.id);
      final Set<String> uniqueTypes = {'TOUS'};

      for (var dish in dishes) {
        if (dish.dishType.libelle.isNotEmpty) {
          uniqueTypes.add(dish.dishType.libelle.toUpperCase());
        }
      }

      if (!mounted) return;

      setState(() {
        foodCategories = uniqueTypes.toList();
        _foodTabController = TabController(
          length: foodCategories.length,
          vsync: this,
        );
      });

      _foodTabController.addListener(() {
        if (_foodTabController.indexIsChanging) {
          setState(() {
            _selectedIndex = _foodTabController.index;
          });
        }
      });

      debugPrint('Types de plats chargés: ${foodCategories.join(", ")}');
    } catch (e) {
      debugPrint('Erreur lors du chargement des types de plats: $e');
    }
  }

  List<DishModel> getFilteredDishes() {
    if (_selectedIndex >= foodCategories.length) return filteredFoodItems;

    final currentTab = foodCategories[_selectedIndex];

    if (currentTab == 'TOUS') {
      return filteredFoodItems;
    } else {
      return filteredFoodItems
          .where((dish) => dish.dishType.libelle.toUpperCase() == currentTab)
          .toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final logoPath = getFilePathResto(widget.restaurant.logoUrl ?? '');
    filteredDishes = getFilteredDishes();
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
                            child: _buildRestaurantInfoCard(logoPath),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSearchField(),
                            const SizedBox(height: 20),
                            _isLoading
                                ? _buildShimmerTabs()
                                : _buildCategoryTabs(),
                            const SizedBox(height: 10),
                            _buildFoodList(),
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
                return itemCount > 0
                    ? PrimaryButton(
                        icon: TablerIcons.shopping_cart_plus,
                        onPressed: () {
                          Navigator.pushNamed(context, AppRoutes.cartscreen);
                        },
                        text: 'Voir mon panier ($itemCount)',
                      )
                    : const SizedBox.shrink();
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryTabs() {
    return Container(
      height: 30,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(5),
      ),
      child: TabBar(
        controller: _foodTabController,
        tabAlignment: TabAlignment.center,
        isScrollable: true,
        dividerHeight: 0,
        indicatorSize: TabBarIndicatorSize.tab,
        labelStyle: AppTextStyles.body(color: AppColors.white),
        unselectedLabelStyle: AppTextStyles.body(color: AppColors.black),
        indicator: BoxDecoration(
          gradient: AppColors.linearGradient,
          borderRadius: BorderRadius.circular(5),
        ),
        tabs: foodCategories
            .map((label) => Tab(
                  child: Center(child: Text(label)),
                ))
            .toList(),
        padding: EdgeInsets.zero,
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      style: AppTextStyles.body(),
      decoration: InputDecoration(
        hintText: "Chercher dans ce restaurant",
        filled: true,
        fillColor: AppColors.white,
        hintStyle: AppTextStyles.body(color: AppColors.mediumGrey),
        prefixIcon: const Icon(TablerIcons.search, size: 25),
        border: _buildInputBorder(),
        enabledBorder: _buildInputBorder(),
        focusedBorder: _buildInputBorder(),
        disabledBorder: _buildInputBorder(),
      ),
      onChanged: (value) {
        setState(() {
          if (value.isEmpty) {
            filteredFoodItems =
                foodItems; // Affiche tous les plats si le champ est vide
          } else {
            filteredFoodItems = foodItems
                .where((dish) =>
                    dish.libelle.toLowerCase().contains(value.toLowerCase()))
                .toList();
          }
        });
      },
    );
  }

  OutlineInputBorder _buildInputBorder() {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: const BorderSide(color: AppColors.lightGrey),
    );
  }

  Widget _buildRestaurantInfoCard(String logoPath) {
    return Container(
      height: 220,
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      margin: const EdgeInsets.symmetric(horizontal: 40),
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundImage: NetworkImage(logoPath),
          ),
          GradientText(
            widget.restaurant.nomEtablissement,
            style: AppTextStyles.title(fontWeight: "bold"),
          ),
          _buildRatingRow(),
          Text(
            '${widget.restaurant.commune}, ${widget.restaurant.localisation}',
            textAlign: TextAlign.center,
            style: AppTextStyles.body(),
          ),
          Text(
            "Ouvert jusqu'à 02:00",
            style: AppTextStyles.body(color: Colors.green),
          ),
          Text(
            "Pizza - Sandwichs - Burger - Poulet - Café - Alcool",
            textAlign: TextAlign.center,
            style: AppTextStyles.body(),
          ),
        ],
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

  Widget _buildFoodList() {
    if (_isLoading) {
      return SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: ListView.builder(
          itemCount: 5,
          itemBuilder: (context, index) => _buildShimmerFoodItem(),
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            PrimaryButton(
              text: 'Réessayer',
              onPressed: _loadRestaurantDishes,
            ),
          ],
        ),
      );
    }
    final dishesToDisplay =
        //.isEmpty ? filteredFoodItems :
        filteredDishes;
    // final dishesToDisplay =
    //     filteredDishes.isEmpty ? filteredFoodItems : filteredDishes;

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.7,
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: dishesToDisplay.length,
        itemBuilder: (context, index) {
          final dish = dishesToDisplay[index];
          return GestureDetector(
            onTap: () {
              Navigator.pushNamed(
                context,
                AppRoutes.fooddetailscreen,
                arguments: dish,
              );
            },
            child: _buildFoodItem(dish),
          );
        },
      ),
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
              try {
                await _apiService.updateCart(cartItem.id!);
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

  Widget _buildShimmerFoodItem() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: SizedBox(
          height: 75,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 96,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: double.infinity,
                      height: 16,
                      color: Colors.white,
                    ),
                    Container(
                      width: 80,
                      height: 12,
                      color: Colors.white,
                    ),
                    Container(
                      width: 100,
                      height: 14,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerTabs() {
    return Container(
      height: 30,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(
              5,
              (index) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Container(
                  width: 60,
                  margin:
                      const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ... _buildFoodItem method and other necessary methods and classes
}
