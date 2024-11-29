import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import '../routes/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/gradient_text.dart';
import '../widgets/primary_button.dart';

class RestaurantScreen extends StatefulWidget {
  const RestaurantScreen({super.key, required this.restaurant});
  final Map<String, dynamic> restaurant;

  @override
  State<RestaurantScreen> createState() => _RestaurantScreenState();
}

class _RestaurantScreenState extends State<RestaurantScreen>
    with SingleTickerProviderStateMixin {
  late TabController _foodTabController;
  int _selectedIndex = 0;

  List<Map<String, dynamic>> cart = [
    {"name": "Shawarma", "quantity": 1},
  ];

  List<Map<String, dynamic>> foodItems = [
    {
      "name": "Poulet pané au citron et à l'ail",
      "time": "30 min",
      "price": "5 500 F CFA",
      "image": "assets/images/food3.png",
      "isNew": true,
    },
    {
      "name": "Double burger au fromage",
      "time": "30 min",
      "price": "5 500 F CFA",
      "image": "assets/images/food4.png",
      "isNew": false,
    },
    {
      "name": "Shawarma",
      "time": "30 min",
      "price": "5 500 F CFA",
      "image": "assets/images/food5.png",
      "isNew": false,
    },
    {
      "name": "Pizza",
      "time": "30 min",
      "price": "5 500 F CFA",
      "image": "assets/images/food6.png",
      "isNew": false,
    },
    {
      "name": "Pizza",
      "time": "30 min",
      "price": "5 500 F CFA",
      "image": "assets/images/food6.png",
      "isNew": false,
    },
    {
      "name": "Pizza",
      "time": "30 min",
      "price": "5 500 F CFA",
      "image": "assets/images/food6.png",
      "isNew": false,
    },
    {
      "name": "Pizza",
      "time": "30 min",
      "price": "5 500 F CFA",
      "image": "assets/images/food6.png",
      "isNew": false,
    },
  ];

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
  }

  @override
  void dispose() {
    _foodTabController.dispose();
    super.dispose();
  }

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
                                    backgroundImage: AssetImage(
                                      widget.restaurant['logo'] ??
                                          'default_logo.png',
                                    ),
                                  ),
                                  GradientText(
                                    widget.restaurant['name'] ??
                                        'Nom du restaurant',
                                    style:
                                        AppTextStyles.title(fontWeight: "bold"),
                                  ),
                                  _buildRatingRow(),
                                  Text(
                                    "Situé à Koumassi Zone 4, Rue du canal en face de la Banque Atlantique",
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
                                itemCount: foodItems.length,
                                itemBuilder: (context, index) {
                                  return GestureDetector(
                                    onTap: () {
                                      debugPrint(foodItems[index].toString());
                                      Navigator.pushNamed(
                                          context, AppRoutes.fooddetailscreen,
                                          arguments: foodItems[index]);
                                    },
                                    child: _buildFoodItem(foodItems[index]),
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
            child: PrimaryButton(
              icon: TablerIcons.shopping_cart_plus,
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.cartscreen);
              },
              text: 'Voir mon panier',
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

  Widget _buildFoodItem(Map<String, dynamic> item) {
    bool isInCart = cart.any((cartItem) => cartItem['name'] == item['name']);
    int quantity = isInCart
        ? cart.firstWhere(
            (cartItem) => cartItem['name'] == item['name'])['quantity']
        : 0;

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
                  child: Image.asset(
                    item['image'],
                    width: 96,
                    height: 80,
                    fit: BoxFit.contain,
                  ),
                ),
                if (item['isNew'] == true)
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
                    item['name'],
                    style:
                        AppTextStyles.body(size: 'text5', fontWeight: 'bold'),
                  ),
                  Row(
                    children: [
                      const Icon(TablerIcons.clock,
                          size: 16, color: Colors.grey),
                      const SizedBox(width: 5),
                      Text(
                        item['time'],
                        style: AppTextStyles.body(color: Colors.grey),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GradientText(
                        item['price'],
                        style: AppTextStyles.body(
                          color: AppColors.primaryRed,
                          fontWeight: 'bold',
                        ),
                      ),
                      if (isInCart)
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
                                    setState(() {
                                      if (quantity > 1) {
                                        cart.firstWhere((cartItem) =>
                                            cartItem['name'] ==
                                            item['name'])['quantity']--;
                                      } else {
                                        cart.removeWhere((cartItem) =>
                                            cartItem['name'] == item['name']);
                                      }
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
                                      cart.firstWhere((cartItem) =>
                                          cartItem['name'] ==
                                          item['name'])['quantity']++;
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        Container(
                          height: 24,
                          padding: const EdgeInsets.symmetric(horizontal: 15),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            gradient: AppColors.linearGradient,
                          ),
                          child: const Center(
                            child: Icon(TablerIcons.shopping_cart,
                                color: AppColors.white, size: 15),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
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
    return Container(
      height: 224,
      width: MediaQuery.of(context).size.width - 60,
      margin: const EdgeInsets.symmetric(horizontal: 30),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        image: DecorationImage(
          image: AssetImage(widget.restaurant['image'] ?? 'default_image.png'),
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
            widget.restaurant['rating']?.toString() ?? '0.0',
            style: AppTextStyles.body(color: AppColors.white, size: "text7"),
          ),
        ],
      ),
    );
  }
}
