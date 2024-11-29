import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:provider/provider.dart';

import '../models/item.dart';
import '../providers/cart_provider.dart';
import '../routes/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../utils/get_file_path.dart';
import '../widgets/gradient_text.dart';
import '../widgets/primary_button.dart';

class ItemSearchScreen extends StatefulWidget {
  final String? foodType;
  final List<Map<String, dynamic>> restaurants;

  const ItemSearchScreen({super.key, this.foodType, required this.restaurants});

  @override
  State<ItemSearchScreen> createState() => _ItemSearchScreenState();
}

class _ItemSearchScreenState extends State<ItemSearchScreen>
    with TickerProviderStateMixin {
  // Ajoutez ces nouvelles déclarations
  Map<String, bool> favorites = {};
  Map<String, AnimationController> _controllers = {};
  Map<String, Animation<double>> _scaleAnimations = {};

  late AnimationController _controller;
  late Animation<double> _sizeAnimation;
  late Animation<Color?> _colorAnimation;

  late TabController _searchTabController;
  late TabController _foodTabController;
  Map<String, dynamic> filterData = {};
  List<String> selectedRestaurant = [];
  TextEditingController searchController = TextEditingController();
  bool isSearching = false;

  final List<Map<String, dynamic>> restaurants = [
    {
      "name": "Agha",
      "logo": "assets/images/aghapic.png",
      "image": "assets/images/res1.png",
      "duration": "35 min",
      "rating": 4.8,
    },
    {
      "name": "Petit Café",
      "logo": "assets/images/petitcafe.png",
      "image": "assets/images/res2.png",
      "duration": "35 min",
      "rating": 4.8,
    },
    {
      "name": "Eric Kayser",
      "logo": "assets/images/kayser.png",
      "image": "assets/images/res3.png",
      "duration": "35 min",
      "rating": 4.8,
    },
    {
      "name": "Hamburger",
      "logo": "assets/images/kayser.png",
      "image": "assets/images/res4.png",
      "duration": "35 min",
      "rating": 4.8,
    },
  ];
  List<Map<String, dynamic>> foodItems = [
    {
      "name": "Poulet pané au citron et à l'ail",
      "time": "30 min",
      "price": "5500 F CFA",
      "image": "assets/images/food3.png",
      "restaurantId": "agha",
    },
    {
      "name": "Double burger au fromage",
      "time": "30 min",
      "price": "5500 F CFA",
      "image": "assets/images/food4.png",
      "restaurantId": "agha",
    },
    {
      "name": "Shawarma",
      "time": "30 min",
      "price": "5500 F CFA",
      "image": "assets/images/food5.png",
      "restaurantId": "agha",
    },
    {
      "name": "Pizza",
      "time": "30 min",
      "price": "5500 F CFA",
      "image": "assets/images/food6.png",
      "restaurantId": "agha",
    },
    {
      "name": "Pizza",
      "time": "30 min",
      "price": "5500 F CFA",
      "image": "assets/images/food6.png",
      "restaurantId": "agha",
    },
    {
      "name": "Pizza",
      "time": "30 min",
      "price": "5500 F CFA",
      "image": "assets/images/food6.png",
      "restaurantId": "agha",
    },
    {
      "name": "Pizza",
      "time": "30 min",
      "price": "5500 F CFA",
      "image": "assets/images/food6.png",
      "restaurantId": "agha",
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

  final List<String> recentItems = [
    'Burger',
    'Pizza',
    'Salade',
    'Sushi',
    'Cripy',
  ];

  final List<String> searchCategories = [
    'Restaurants',
    'Boutiques',
    'Magazins',
    'Courses',
    'Services',
  ];

  List<Map<String, dynamic>> filterResto = [];

  //FUNCs
  void _filterRestaurants(String query) {
    print('QUERRRYYY avant---> $query, et tout le $filterResto');
    if (query.isEmpty) {
      setState(() {
        filterResto = widget.restaurants;
        // filterResto = widget.foodt;
      });
    } else {
      setState(() {
        filterResto = widget.restaurants.where((restaurant) {
          final name = restaurant["name"] ?? "";
          return name.toLowerCase().contains(query.toLowerCase());
        }).toList();
      });
      print('ici cest $filterResto  <--------');
    }
  }

  @override
  void initState() {
    super.initState();

    filterResto = widget.restaurants;

    _searchTabController =
        TabController(length: searchCategories.length, vsync: this);

    // Initialiser _foodTabController avec l'index correspondant à foodType
    int initialIndex = 0;
    if (widget.foodType != null) {
      initialIndex = foodCategories.indexOf(widget.foodType!);
      if (initialIndex == -1)
        initialIndex = 0; // Si foodType n'est pas trouvé, utiliser l'index 0
    }

    _foodTabController = TabController(
      length: foodCategories.length,
      vsync: this,
      initialIndex: initialIndex,
    );

    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _sizeAnimation = Tween<double>(begin: 0, end: 30).animate(_controller);
    _colorAnimation = ColorTween(
      begin: AppColors.white,
      end: AppColors.primaryRed,
    ).animate(_controller);

    // Initialiser les favoris
    for (var restaurant in restaurants) {
      String name = restaurant["name"];
      favorites[name] = false;
      _controllers[name] = AnimationController(
        duration: const Duration(milliseconds: 300),
        vsync: this,
      );
      _scaleAnimations[name] = TweenSequence<double>([
        TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.5), weight: 1),
        TweenSequenceItem(tween: Tween(begin: 1.5, end: 1.0), weight: 1),
      ]).animate(CurvedAnimation(
        parent: _controllers[name]!,
        curve: Curves.easeInOut,
      ));
    }
  }

  @override
  void dispose() {
    _searchTabController.dispose();
    _foodTabController.dispose();
    _controller.dispose();
    // Disposez les contrôleurs d'animation
    _controllers.values.forEach((controller) => controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                children: [
                  Expanded(
                    child: selectedRestaurant.isEmpty
                        ? TextFormField(
                            controller: searchController,
                            onChanged: (value) {
                              setState(() {
                                isSearching = value.isNotEmpty;
                                _filterRestaurants(value);
                              });
                            },
                            style: AppTextStyles.body(),
                            decoration: InputDecoration(
                              hintText: "Chercher ici...",
                              filled: true,
                              fillColor: AppColors.white,
                              hintStyle: AppTextStyles.body(
                                  color: AppColors.mediumGrey),
                              prefixIcon:
                                  const Icon(TablerIcons.search, size: 25),
                              suffixIcon: isSearching
                                  ? GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          searchController.clear();
                                          isSearching = false;
                                          _filterRestaurants('');
                                        });
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.all(12),
                                        child: Container(
                                          height: 16,
                                          width: 16,
                                          decoration: const BoxDecoration(
                                            color: AppColors.mediumGrey,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Center(
                                            child: Icon(TablerIcons.x,
                                                size: 13,
                                                color: AppColors.white),
                                          ),
                                        ),
                                      ),
                                    )
                                  : null,
                              border: _buildInputBorder(),
                              enabledBorder: _buildInputBorder(),
                              focusedBorder: _buildInputBorder(),
                              disabledBorder: _buildInputBorder(),
                            ),
                          )
                        : Container(
                            height: 43, // Ajoutez une hauteur fixe
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 5),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: Colors.grey.shade400),
                            ),
                            child: Row(
                              children: [
                                const Icon(TablerIcons.search,
                                    size: 25, color: AppColors.mediumGrey),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children:
                                          selectedRestaurant.map((restaurant) {
                                        return Padding(
                                          padding:
                                              const EdgeInsets.only(right: 8),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: AppColors.primaryOrange
                                                  .withOpacity(0.2),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                DefaultTextStyle(
                                                  style: AppTextStyles.body(
                                                    size: 'text5',
                                                    color: AppColors.mediumGrey,
                                                  ),
                                                  child: Text(restaurant),
                                                ),
                                                const SizedBox(width: 4),
                                                GestureDetector(
                                                  onTap: () {
                                                    setState(() {
                                                      selectedRestaurant
                                                          .remove(restaurant);
                                                      if (selectedRestaurant
                                                          .isEmpty) {
                                                        filterData.remove(
                                                            'restaurants');
                                                      } else {
                                                        filterData[
                                                                'restaurants'] =
                                                            selectedRestaurant;
                                                      }
                                                    });
                                                  },
                                                  child: Container(
                                                    padding:
                                                        const EdgeInsets.all(2),
                                                    decoration: BoxDecoration(
                                                      color: AppColors
                                                          .mediumGrey
                                                          .withOpacity(0.5),
                                                      shape: BoxShape.circle,
                                                    ),
                                                    child: const Center(
                                                      child: Icon(TablerIcons.x,
                                                          size: 10,
                                                          weight: 10,
                                                          color:
                                                              AppColors.white),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () async {
                      final result = await Navigator.pushNamed(
                          context, AppRoutes.filteritemscreen);
                      if (result != null && result is Map<String, dynamic>) {
                        setState(() {
                          filterData = result;
                          selectedRestaurant = filterData['restaurants'] ?? '';
                        });
                        // Utilisez filterData pour mettre à jour votre recherche ou votre affichage
                        print('Données du filtre : $filterData');
                      }
                    },
                    child: const Icon(TablerIcons.adjustments_horizontal,
                        size: 30),
                  ),
                ],
              ),
            ),
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: isSearching
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Align(
                          alignment: Alignment.center,
                          child: Container(
                            height: 30,
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: TabBar(
                              controller: _searchTabController,
                              tabAlignment: TabAlignment.center,
                              isScrollable: true,
                              dividerHeight: 0,
                              indicatorSize: TabBarIndicatorSize.tab,
                              labelStyle: AppTextStyles.body(
                                  size: "text7", color: AppColors.white),
                              unselectedLabelStyle: AppTextStyles.body(
                                  size: "text7", color: AppColors.black),
                              indicator: BoxDecoration(
                                gradient: AppColors.linearGradient,
                                borderRadius: BorderRadius.circular(5),
                              ),
                              tabs: searchCategories
                                  .map((itemCategorie) => Tab(
                                        child:
                                            Center(child: Text(itemCategorie)),
                                      ))
                                  .toList(),
                              padding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Expanded(
                          child: filterResto.isEmpty
                              ? Center(child: Text("Aucun resultat trouvé"))
                              : ListView.builder(
                                  shrinkWrap: true,
                                  physics: const BouncingScrollPhysics(),
                                  itemCount: filterResto.length,
                                  itemBuilder: (context, index) {
                                    print("Filter Results: $filterResto");
                                    //final restaurant = restaurants[index];
                                    final restaurant = filterResto[index];
                                    // Vérifiez et gérez les valeurs nulles
                                    final logoPath =
                                        getFilePath(restaurant["logo"]);

                                    final name = restaurant["name"] ??
                                        "Nom non disponible";
                                    final image = logoPath;
                                    final logo = logoPath;
                                    //final duration = restaurant["duration"] ?? "Durée non définie";
                                    //final rating = restaurant["rating"] ?? 0.0;

                                    print("Restaurant: $name, "
                                        "$logoPath, "
                                        //"$duration, "
                                        //"$rating"
                                        );

                                    return GestureDetector(
                                      onTap: () {
                                        print(restaurant);
                                        Navigator.pushNamed(
                                          context,
                                          AppRoutes.restaurantscreen,
                                          arguments: restaurant,
                                        );
                                      },
                                      child: _buildRestaurantItem(
                                        name: name,
                                        image: image,
                                        //duration: duration,
                                        //rating: rating,
                                        logo: logoPath,
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GradientText(
                              'Récents',
                              style: AppTextStyles.body(
                                size: 'text4',
                                fontWeight: 'bold',
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 40,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                shrinkWrap: true,
                                itemCount: recentItems.length,
                                itemBuilder: (context, index) {
                                  return _buildRecentChip(recentItems[index]);
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Container(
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
                            labelStyle:
                                AppTextStyles.body(color: AppColors.white),
                            unselectedLabelStyle:
                                AppTextStyles.body(color: AppColors.black),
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
                        ),
                        const SizedBox(height: 10),
                        Expanded(
                          child: ListView.builder(
                            itemCount: foodItems.length,
                            itemBuilder: (context, index) {
                              return GestureDetector(
                                  onTap: () {
                                    Navigator.pushNamed(
                                        context, AppRoutes.fooddetailscreen,
                                        arguments: foodItems[index]);
                                  },
                                  child: _buildFoodItem(foodItems[index]));
                            },
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
        Consumer<CartProvider>(
          builder: (context, cart, child) {
            if (cart.items.isEmpty) return const SizedBox.shrink();

            return Positioned(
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
                  text:
                      'Voir mon panier (${cart.itemCount} ${cart.itemCount > 1 ? 'articles' : 'article'})',
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildFoodItem(Map<String, dynamic> item) {
    return Consumer<CartProvider>(builder: (context, cartProvider, snapshot) {
      // Vérifier si l'article est dans le panier
      final cartItem = cartProvider.getItemByName(item['name']);
      final bool isInCart = cartItem != null;

      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: SizedBox(
          height: 75,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                                      cartProvider
                                          .decrementQuantity(cartItem.id);
                                    },
                                  ),
                                ),
                                Text(
                                  '${cartItem.quantity}',
                                ),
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
                                      cartProvider.addItem(cartItem);
                                    },
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          GestureDetector(
                            onTap: () {
                              try {
                                cartProvider.addItem(
                                  Item(
                                    id: DateTime.now()
                                        .toString(), // ID unique basé sur le timestamp
                                    name: item['name'],
                                    image: item['image'],
                                    price: double.parse(
                                        item['price'].replaceAll(' F CFA', '')),
                                    duration: item['time'],
                                    quantity: 1,
                                    restaurantId: item['restaurantId'],
                                  ),
                                );
                              } catch (e) {
                                print(e);
                              }
                            },
                            child: Container(
                              height: 24,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 15),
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
    });
  }

  Widget _buildRecentChip(String label) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Chip(
        side: BorderSide.none,
        label: Text(
          label,
          style: AppTextStyles.body(
            color: AppColors.mediumGrey,
          ),
        ),
        backgroundColor: Colors.grey.shade200,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }

  OutlineInputBorder _buildInputBorder() {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: const BorderSide(color: AppColors.lightGrey),
    );
  }

  Widget _buildRestaurantItem({
    required String? name,
    required String? image,
    required String? logo,
    //required String? duration,
    //required double? rating,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.network(
                  image ?? "assets/icons/icon768.png",
                  width: double.infinity,
                  height: 150,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  height: 40,
                  width: 40,
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    image: DecorationImage(
                      image: NetworkImage(
                        image ?? "assets/icons/icon768.png",
                      ),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      HapticFeedback.lightImpact();
                      final isFavorite =
                          favorites[name ?? "Nom non disponible"] =
                              !(favorites[name] ?? false);

                      if (_controllers.containsKey(name) &&
                          _controllers[name] != null) {
                        if (isFavorite) {
                          _controllers[name]!.forward();
                        } else {
                          _controllers[name]!.reverse();
                        }
                      } else {
                        print("Controller manquant pour : $name");
                      }
                    });
                  },
                  child: AnimatedBuilder(
                    //animation: _controllers[name]!,
                    /*animation: _controllers[name] ?? AnimationController(
                    vsync: this,
                    duration: const Duration(milliseconds: 500),
                    ),*/
                    animation: _controllers.containsKey(name) &&
                            _controllers[name] != null
                        ? _controllers[name]!
                        : AlwaysStoppedAnimation(0.0),

                    builder: (context, child) {
                      return Transform.scale(
                        //scale: _scaleAnimations[name]!.value,
                        scale: _scaleAnimations.containsKey(name) &&
                                _scaleAnimations[name] != null
                            ? _scaleAnimations[name]!.value
                            : 1.0, // Valeur par défaut

                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.black.withOpacity(0.5),
                          ),
                          // child: Icon(
                          //
                          //   favorites[name]!
                          //
                          //       ? TablerIcons.heart_filled
                          //       : TablerIcons.heart,
                          //   color: favorites[name]!
                          //       ? AppColors.primaryRed
                          //       : AppColors.white,
                          //   size: 20,
                          // ),
                          child: Icon(
                            favorites.containsKey(name) &&
                                    favorites[name] == true
                                ? TablerIcons.heart_filled
                                : TablerIcons.heart,
                            color: favorites.containsKey(name) &&
                                    favorites[name] == true
                                ? AppColors.primaryRed
                                : AppColors.white,
                            size: 20,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name ?? "Nom non disponible",
                style: AppTextStyles.body(size: "text5", fontWeight: "bold"),
              ),
              const SizedBox(height: 5),
              Row(
                  /*children: [
                  Text(
                    '$duration  | ',
                    style: AppTextStyles.body(color: Colors.grey),
                  ),
                  const Icon(Icons.star, color: Colors.amber, size: 16),
                  Text(
                    ' $rating',
                    style: AppTextStyles.body(color: Colors.grey),
                  ),
                ],*/
                  ),
            ],
          ),
        ],
      ),
    );
  }
}
