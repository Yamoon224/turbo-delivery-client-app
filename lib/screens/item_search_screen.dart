import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import '../api/api_client.dart';
import '../models/cart_item_model.dart';
import '../models/item.dart';
import '../models/restaurant_model.dart';
import '../providers/cart_provider.dart';
import '../repositories/user_repository.dart';
import '../providers/favorite_provider.dart';
import '../routes/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../utils/get_file_path.dart';
import '../widgets/build_result_search.dart';
import '../widgets/gradient_text.dart';
import '../widgets/primary_button.dart';
import '../services/api_service.dart';
import '../models/dish_model.dart';

class ItemSearchData {
  final String? foodType;
  final List<String>? restaurants;
  final String? commune;
  final int? price;

  ItemSearchData({this.foodType, this.restaurants, this.commune, this.price});
}

class ItemSearchScreen extends StatefulWidget {
  final String? foodType;
  final List<RestaurantModel>? restaurants;

  const ItemSearchScreen({super.key, this.foodType, this.restaurants});

  @override
  State<ItemSearchScreen> createState() => _ItemSearchScreenState();
}

class _ItemSearchScreenState extends State<ItemSearchScreen>
    with TickerProviderStateMixin {
  final ApiService _apiService = ApiService(UserRepository(ApiClient()));
  List<DishModel> _dishes = [];
  bool _isLoading = false;
  String? _error;

  Map<String, bool> favorites = {};
  late final Map<String, AnimationController> _controllers = {};
  late final Map<String, Animation<double>> _scaleAnimations = {};
  final Map<String, Animation<double>> _rotationAnimations = {};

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
  // List<Map<String, dynamic>> foodItems = [
  //   {
  //     "name": "Poulet pané au citron et à l'ail",
  //     "time": "30 min",
  //     "price": "5500 F CFA",
  //     "image": "assets/images/food3.png",
  //     "restaurantId": "agha",
  //   },
  //   {
  //     "name": "Double burger au fromage",
  //     "time": "30 min",
  //     "price": "5500 F CFA",
  //     "image": "assets/images/food4.png",
  //     "restaurantId": "agha",
  //   },
  //   {
  //     "name": "Shawarma",
  //     "time": "30 min",
  //     "price": "5500 F CFA",
  //     "image": "assets/images/food5.png",
  //     "restaurantId": "agha",
  //   },
  //   {
  //     "name": "Pizza",
  //     "time": "30 min",
  //     "price": "5500 F CFA",
  //     "image": "assets/images/food6.png",
  //     "restaurantId": "agha",
  //   },
  //   {
  //     "name": "Pizza",
  //     "time": "30 min",
  //     "price": "5500 F CFA",
  //     "image": "assets/images/food6.png",
  //     "restaurantId": "agha",
  //   },
  //   {
  //     "name": "Pizza",
  //     "time": "30 min",
  //     "price": "5500 F CFA",
  //     "image": "assets/images/food6.png",
  //     "restaurantId": "agha",
  //   },
  //   {
  //     "name": "Pizza",
  //     "time": "30 min",
  //     "price": "5500 F CFA",
  //     "image": "assets/images/food6.png",
  //     "restaurantId": "agha",
  //   },
  // ];

  List<String> foodCategories = [];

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

  List<RestaurantModel> filterResto = [];
  List<DishModel> _foodResults = [];

  //FUNCs
  Future<void> _searchFood(String query) async {
    try {
      final foodResults = await _apiService.getAllFood();

      final filteredFood = foodResults
          .where((food) =>
              food.libelle.toLowerCase().contains(query.toLowerCase()))
          .toList();

      setState(() {
        _foodResults = filteredFood;
      });
    } catch (e) {
      debugPrint('Error searching: $e');
      // Handle the error, e.g., show an error message to the user
    }
  }

  Future<void> _searchFoodWithCondition(
      {required String query,
      required String selectedRestaurant,
      required int minPrice,
      required int maxPrice}) async {
    try {
      final foodResults = await _apiService.getAllFood();
      /* final filteredFood = foodResults.where((food) =>
          food.libelle.toLowerCase().contains(query.toLowerCase())).toList();*/
      // Appliquer les filtres
      final filteredFood = foodResults.where((food) {
        final matchesQuery =
            food.dishType.libelle.toLowerCase().contains(query.toLowerCase());
        final matchesRestaurant = selectedRestaurant.isEmpty ||
            food.restaurant.nomEtablissement.toLowerCase() ==
                selectedRestaurant.toLowerCase();
        final matchesPrice = (minPrice == null || food.price >= minPrice) &&
            (maxPrice == null || food.price <= maxPrice);

        return matchesQuery && matchesRestaurant && matchesPrice;
      }).toList();

      setState(() {
        _foodResults = filteredFood;
      });
      print('filteredFood: $_foodResults');
    } catch (e) {
      debugPrint('Error searching: $e');
      // Handle the error, e.g., show an error message to the user
    }
  }

  //
  /*void _filterRestaurants(String query) {
    if (query.isEmpty) {
      setState(() {
        filterResto = widget.restaurants ?? [];
        // filterResto = widget.foodt;
      });
    } else {
      setState(() {
        filterResto = widget.restaurants?.where((restaurant) {
              final name = restaurant.nomEtablissement;
              return name.toLowerCase().contains(query.toLowerCase());
            }).toList() ??
            [];
      });
    }
  }*/
  //
  Future<void> _loadCart() async {
    await Provider.of<CartProvider>(context, listen: false)
        .loadCartFromServer();
  }

  @override
  void initState() {
    super.initState();
    Provider.of<FavoriteProvider>(context, listen: false)
        .loadFavorites(context);
    _foodTabController = TabController(
      length: foodCategories.length,
      vsync: this,
    );
    // Ajouter un listener pour gérer les changements d'onglets
    _foodTabController.addListener(() {
      if (_foodTabController.indexIsChanging) {
        setState(() {});
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCart();
      _loadDishTypes();
    });
    _loadDishes();
    filterResto = widget.restaurants ?? [];

    _searchTabController =
        TabController(length: searchCategories.length, vsync: this);

    int initialIndex =
        widget.foodType != null ? foodCategories.indexOf(widget.foodType!) : 0;
    initialIndex = initialIndex == -1 ? 0 : initialIndex;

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

    for (var restaurant in restaurants) {
      final name = restaurant["name"] as String;
      favorites[name] = false;

      _controllers[name] = AnimationController(
        duration: const Duration(milliseconds: 300),
        vsync: this,
      );

      _scaleAnimations[name] = TweenSequence<double>([
        TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.5), weight: 1),
        TweenSequenceItem(tween: Tween(begin: 1.5, end: 1.0), weight: 1),
      ]).animate(
        CurvedAnimation(
          parent: _controllers[name]!,
          curve: Curves.easeInOut,
        ),
      );
    }
  }

  Future<void> _loadDishes() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final dishes = await _apiService.getAllFood();
      setState(() {
        _dishes = dishes;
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
      final dishes = await _apiService.getAllFood();
      final Set<String> uniqueTypes = {'TOUS'};

      for (var dish in dishes) {
        if (dish.dishType.libelle.isNotEmpty) {
          uniqueTypes.add(dish.dishType.libelle.toUpperCase());
        }
      }

      if (!mounted) return;

      int initialIndex = 0;
      if (widget.foodType != null) {
        final index =
            uniqueTypes.toList().indexOf(widget.foodType!.toUpperCase());
        initialIndex = index >= 0 ? index : 0;
      }

      final newController = TabController(
        length: uniqueTypes.length,
        vsync: this,
        initialIndex: initialIndex,
      );

      setState(() {
        foodCategories = uniqueTypes.toList();
        _foodTabController.dispose();
        _foodTabController = newController;
      });

      _foodTabController.addListener(() {
        if (_foodTabController.indexIsChanging) {
          setState(() {});
        }
      });

      debugPrint('Types de plats chargés: ${foodCategories.join(", ")}');
    } catch (e) {
      debugPrint('Erreur lors du chargement des types de plats: $e');
    }
  }

  List<DishModel> getFilteredDishes() {
    if (_foodTabController.index >= foodCategories.length) return _dishes;

    final currentTab = foodCategories[_foodTabController.index];
    debugPrint('Filtre actuel: $currentTab');

    if (currentTab == 'TOUS') {
      return _dishes;
    } else {
      return _dishes
          .where((dish) => dish.dishType.libelle == currentTab)
          .toList();
    }
  }

  Widget _buildFoodList() {
    if (_isLoading) {
      return ListView.builder(
        itemCount: 5,
        itemBuilder: (context, index) => _buildShimmerFoodItem(),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            PrimaryButton(
              onPressed: _loadDishes,
              text: 'Réessayer',
            ),
          ],
        ),
      );
    }

    final filteredDishes = getFilteredDishes();
    final dishesToDisplay = filteredDishes.isEmpty ? _dishes : filteredDishes;

    return ListView.builder(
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

  Widget _buildFoodItem(DishModel dish) {
    return Consumer<CartProvider>(
      builder: (context, cartProvider, snapshot) {
        final imageUrl = getFilePathResto(dish.imageUrl);
        final cartItem = cartProvider.getItemById(dish.id);
        final bool isInCart = cartProvider.isInCart(dish.id);

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: SizedBox(
            height: 75,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    imageUrl,
                    width: 96,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 96,
                        height: 80,
                        color: Colors.grey[300],
                        child: const Icon(Icons.error),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        dish.libelle,
                        style: AppTextStyles.body(
                            size: 'text5', fontWeight: 'bold'),
                      ),
                      Row(
                        children: [
                          const Icon(TablerIcons.clock,
                              size: 16, color: Colors.grey),
                          const SizedBox(width: 5),
                          Text(
                            "${dish.cookTime}",
                            style: AppTextStyles.body(color: Colors.grey),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GradientText(
                            '${dish.price} F CFA',
                            style: AppTextStyles.body(
                              color: AppColors.primaryRed,
                              fontWeight: 'bold',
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
      },
    );
  }

  @override
  void dispose() {
    _foodTabController.removeListener(() {});
    _foodTabController.dispose();
    _searchTabController.dispose();
    _controller.dispose();
    // Disposez les contrôleurs d'animation
    _controllers.values.forEach((controller) => controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    //final itemSearchData = ModalRoute.of(context)!.settings.arguments as itemSearchData;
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
                                _searchFood(value);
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
                                          child: Center(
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
                                                        searchController
                                                            .clear();
                                                        isSearching = false;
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
                                                    child: Center(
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
                      print("chiennnnnnnnn");
                      print(result);
                      if (result != null && result is Map<String, dynamic>) {
                        setState(() {
                          filterData = result;
                          selectedRestaurant = [filterData['restaurants']];
                          isSearching = true;
                          //_searchFood([filterData['type']]);
                          String? typeS = filterData['type'];
                          String restaurantS = filterData['restaurants'] is List
                              ? filterData['restaurants'].isNotEmpty
                                  ? filterData['restaurants'][0]
                                  : ""
                              : filterData['restaurants'];
                          /*String priceStartS = filterData['priceStart'] is List
                              ? filterData['priceStart'][0]
                              : filterData['priceStart'];
                          String priceEndS = filterData['priceEnd'] is List
                              ? filterData['priceEnd'][0]
                              : filterData['priceEnd'];*/
                          //_searchFood(type);
                          print("typeSssssss : $typeS");
                          _searchFoodWithCondition(
                              query: typeS ?? '',
                              selectedRestaurant: restaurantS,
                              minPrice: filterData['priceStart'],
                              //1000.0,
                              maxPrice: filterData['priceEnd']
                              //6000.0,
                              );

                          /*  ResultSearch(restaurantName: filterData['restaurants'], image: "",
                            restoId: "", logo: "", cookTime: '', price: null, isDish: true, foodName: filterData['type'] , arguments: null,);
                        */
                        });
                        print('Données du TYPE : ${[filterData['type']]}');
                        // Utilisez filterData pour mettre à jour votre recherche ou votre affichage
                        print('Données du filtre : $filterData');
                        /* _buildResultsList(name: filterData[0], image: "",
                            restoId: "", logo: "");*/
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
                              tabs: searchCategories
                                  .map((label) => Tab(child: Text(label)))
                                  .toList(),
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
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Expanded(
                          child: _foodResults.isEmpty
                              ? const Center(
                                  child: Text("Aucun resultat trouvé"))
                              : ListView.builder(
                                  shrinkWrap: true,
                                  physics: const BouncingScrollPhysics(),
                                  itemCount: _foodResults.length,
                                  itemBuilder: (context, index) {
                                    //final restaurant = restaurants[index];
                                    final food = _foodResults[index];

                                    final restaurantName =
                                        food.restaurant.nomEtablissement;
                                    final libele = food.libelle;

                                    // Vérifiez et gérez les valeurs nulles
                                    final image =
                                        getFilePathResto(food.imageUrl ?? '');
                                    final logoPath = getFilePathResto(
                                        food.restaurant.logoUrl ?? '');

                                    final duration = food.cookTime;
                                    final price = food.price;
                                    //final rating = restaurant["rating"] ?? 0.0;

                                    return GestureDetector(
                                      child: ResultSearch(
                                        restaurantName: restaurantName,
                                        image: image,
                                        restoId: food.restaurant.id,
                                        //rating: rating,
                                        logo: logoPath,
                                        cookTime: duration,
                                        price: price, isDish: true,
                                        foodName: libele, arguments: food,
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
                        _isLoading
                            ? _buildShimmerTabs()
                            : Container(
                                height: 30,
                                decoration: BoxDecoration(
                                  border:
                                      Border.all(color: Colors.grey.shade300),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: TabBar(
                                  controller: _foodTabController,
                                  tabAlignment: TabAlignment.center,
                                  isScrollable: true,
                                  dividerHeight: 0,
                                  indicatorSize: TabBarIndicatorSize.tab,
                                  labelStyle: AppTextStyles.body(
                                      color: AppColors.white),
                                  unselectedLabelStyle: AppTextStyles.body(
                                      color: AppColors.black),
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
                          child: _buildFoodList(),
                        ),
                        const SizedBox(height: 10),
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
                  animate: true,
                  //animate: true,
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

  Widget _buildResultsList(
      {required String name,
      required String image,
      required String restoId,
      required String logo}) {
    if (_foodResults.isEmpty) {
      return Center(
          child: Padding(
        padding: const EdgeInsets.only(top: 70),
        child: Text(
          "Aucun résultat trouvé",
          style: AppTextStyles.body(color: Colors.grey),
        ),
      ));
    }

    return Column(
      children: [
        // Afficher les plats filtrés
        if (_foodResults.isNotEmpty)
          ..._foodResults.map((food) => _buildResultItem(
                foodName: food.libelle,
                image: getFilePathResto(food.imageUrl),
                logo: getFilePathResto(food.restaurant.logoUrl ?? ''),
                cookTime: food.cookTime,
                price: food.price,
                restaurantName: food.restaurant.nomEtablissement,
                isDish: true,
                id: '',
                arguments: food,
              )),
      ],
    );
  }

  //
  Widget _buildResultItem({
    required String restaurantName,
    required String id,
    required String? image,
    required String? logo,
    required String? cookTime,
    required int? price,
    required bool isDish,
    required String foodName,
    required dynamic arguments,
  }) {
    final favoriteState = Provider.of<FavoriteProvider>(context);
    return GestureDetector(
        onTap: () {
          if (isDish) {
            // Navigation vers les détails du plat
            Navigator.pushNamed(
              context,
              AppRoutes.fooddetailscreen,
              arguments: arguments, // Passez le plat comme argument
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: image != null
                        ? Image.network(
                            image,
                            width: double.infinity,
                            height: 150,
                            fit: BoxFit.cover,
                          )
                        : Image.asset(
                            "assets/icons/icon768.png",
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
                          image: logo != null
                              ? NetworkImage(logo)
                              : const AssetImage("assets/icons/icon768.png"),
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                  if (!isDish)
                    Positioned(
                      top: 10,
                      right: 10,
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            HapticFeedback.lightImpact();
                            favoriteState.toggleFavorite(id);
                            final isFavorite = favorites[restaurantName] =
                                !(favorites[restaurantName] ?? false);

                            if (_controllers.containsKey(restaurantName) &&
                                _controllers[restaurantName] != null) {
                              if (isFavorite) {
                                _controllers[restaurantName]!.forward();
                              } else {
                                _controllers[restaurantName]!.reverse();
                              }
                            } else {
                              print(
                                  "Controller manquant pour : $restaurantName");
                            }
                          });
                          _controllers[restaurantName]?.reset();
                          _controllers[restaurantName]?.forward();
                        },
                        child: AnimatedBuilder(
                          animation: _controllers[restaurantName] ??
                              AlwaysStoppedAnimation(0),
                          builder: (context, child) {
                            return Transform.scale(
                              scale: _scaleAnimations[restaurantName]?.value ??
                                  1.0,
                              child: Transform.rotate(
                                angle: (_rotationAnimations[restaurantName]
                                            ?.value ??
                                        0) *
                                    3.14159,
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.black.withOpacity(0.5),
                                  ),
                                  child: Icon(
                                    favoriteState.isFavorite(id)
                                        ? TablerIcons.heart_filled
                                        : TablerIcons.heart,
                                    color: favoriteState.isFavorite(id)
                                        ? AppColors.primaryRed
                                        : AppColors.white,
                                    size: 20,
                                  ),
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
                    restaurantName,
                    style:
                        AppTextStyles.body(size: "text5", fontWeight: "bold"),
                  ),
                  const SizedBox(height: 5),
                  if (isDish) ...[
                    Row(
                      children: [
                        Text(
                          foodName,
                          style: AppTextStyles.body(),
                        ),
                        const SizedBox(height: 5),
                        const Icon(TablerIcons.clock,
                            size: 15, color: Colors.grey),
                        Text(
                          ' $cookTime',
                          style: AppTextStyles.body(color: Colors.grey),
                        ),
                        /*  Text(
                   const Icon(Icons.star, color: Colors.amber, size: 16),
                    '| $rating',
                    style: AppTextStyles.body(color: Colors.grey),
                  ),*/
                      ],
                    ),
                  ],
                  if (!isDish) const SizedBox.shrink(),
                ],
              )
            ],
          ),
        ));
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
    required String restoId,
    //required String? duration,
    //required double? rating,
  }) {
    final favoriteState = Provider.of<FavoriteProvider>(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: image != null
                    ? Image.network(
                        image,
                        width: double.infinity,
                        height: 150,
                        fit: BoxFit.cover,
                      )
                    : Image.asset(
                        "assets/icons/icon768.png",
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
                      favoriteState.toggleFavorite(restoId);
                      final isFavorite =
                          favorites[name ?? "Nom non disponible"] =
                              !(favorites[name] ?? false);

                      if (favorites[name] == true) {
                        _controllers[name]?.forward();
                      } else {
                        _controllers[name]?.reverse();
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
                      final scale = _scaleAnimations[name]?.value ?? 1.0;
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
                          child: Icon(
                            favoriteState.isFavorite(restoId)
                                ? TablerIcons.heart_filled
                                : TablerIcons.heart,
                            color: favoriteState.isFavorite(restoId)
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
}
