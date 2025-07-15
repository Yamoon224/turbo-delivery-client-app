// lib/screens/home_screen.dart
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:provider/provider.dart';
import 'package:turbodeliveryclient/widgets/primary_button.dart';
import '../api/api_client.dart';
import '../models/dish_model.dart';
import '../models/order_model.dart';
import 'package:shimmer/shimmer.dart';
import '../models/restaurant_model.dart';
import '../providers/favorite_provider.dart';
import '../providers/restaurant_provider.dart';
import '../repositories/user_repository.dart';
import '../routes/app_routes.dart';
import '../services/api_service.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../utils/get_file_path.dart';
import '../utils/snackbar_utils.dart';
import '../widgets/gradient_text.dart';
import '../widgets/search_text_field.dart';

class HomeContainer extends StatefulWidget {
  static final GlobalKey<_HomeContainerState> globalKey = GlobalKey();

  final bool isLoading;
  const HomeContainer({super.key, required this.isLoading});

  @override
  State<HomeContainer> createState() => _HomeContainerState();
}

class _HomeContainerState extends State<HomeContainer>
    with SingleTickerProviderStateMixin {
  final ApiService _apiService = ApiService(UserRepository(ApiClient()));

  final bool _isLoading = false;
  bool _showPromotionBanner = true;
  bool isSearching = false;
  bool isDish = false;
  bool _isLoadingOrders = true;

  String query = '';

  int _selectedIndex = 0;

  late AnimationController _controller;
  late Animation<double> _animation;

  final Map<String, AnimationController> _controllers = {};
  final Map<String, Animation<double>> _scaleAnimations = {};
  final Map<String, Animation<double>> _rotationAnimations = {};
  Map<String, bool> favorites = {};

  List<OrderModel> _currentOrders = [];
  List<DishModel> _foodResults = [];
  List<RestaurantModel> _restaurantResults = [];

  final List<String> searchCategories = [
    'Restaurants',
    'Boutiques',
    'Magazins',
    'Courses',
    'Services',
  ];
  //waiting
  final List<Map<String, String>> _partners = [
    /*{"name": "Agha", "logo": "assets/images/agha.png"},
    {"name": "DIA Fashion", "logo": "assets/images/diapic.png"},
    // {"name": "Carrefour", "logo": "assets/images/carrefour.png"},
    // {"name": "Burger King", "logo": "assets/images/burgerking.png"},*/
  ];

  // Combinez les listes d'articles alimentaires et non alimentaires
  final List<Map<String, dynamic>> _allItems = [
    // Articles alimentaires
    /*{
      "title": "Espeto de frango avec bacon",
      "vendor": "Agha",
      "duration": "45 min",
      "imagePath": "assets/images/food1.png",
      "type": "food"
    },
    {
      "title": "Frita d'Ignames",
      "vendor": "Agha",
      "duration": "45 min",
      "imagePath": "assets/images/food2.png",
      "type": "food"
    },
    {
      "title": "Poulet grillé aux herbes",
      "vendor": "Kayser",
      "duration": "30 min",
      "imagePath": "assets/images/food2.png",
      "type": "food"
    },
    {
      "title": "Salade César",
      "vendor": "Agha",
      "duration": "15 min",
      "imagePath": "assets/images/food1.png",
      "type": "food"
    },
    {
      "title": "Pizza Margherita",
      "vendor": "Agha",
      "duration": "20 min",
      "imagePath": "assets/images/food1.png",
      "type": "food"
    },
    {
      "title": "Sushi assortis",
      "vendor": "Agha",
      "duration": "25 min",
      "imagePath": "assets/images/food1.png",
      "type": "food"
    },*/
    // Articles non alimentaires
    /*{
      "title": "Sandales en cuir couleur jaune",
      "vendor": "Agha",
      "price": "10000 FCFA",
      "imagePath": "assets/images/food2.png",
      "type": "non_food"
    },
    {
      "title": "Robe d'été fleurie",
      "vendor": "DIA Fashion",
      "price": "10000 FCFA",
      "imagePath": "assets/images/sandal.png",
      "type": "non_food"
    },
    {
      "title": "Robe d'été fleurie",
      "vendor": "DIA Fashion",
      "price": "10000 FCFA",
      "imagePath": "assets/images/bag.jpg",
      "type": "pub"
    },
    {
      "title": "Sac à main en cuir",
      "vendor": "DIA Fashion",
      "price": "10000 FCFA",
      "imagePath": "assets/images/sandal.png",
      "type": "non_food"
    },
    {
      "title": "Sandales femmes",
      "vendor": "DIA Fashion",
      "price": "10000 FCFA",
      "imagePath": "assets/images/sandal.png",
      "type": "non_food"
    },
    {
      "title": "Chemise en lin pour homme",
      "vendor": "DIA Fashion",
      "price": "10000 FCFA",
      "imagePath": "assets/images/sandal.png",
      "type": "non_food"
    },
    {
      "title": "Offres spéciales chaussures",
      "vendor": "DIA Fashion",
      "duration": "Limitée",
      "imagePath": "assets/images/shoes.jpg",
      "type": "pub"
    },*/
  ];

  @override
  void initState() {
    super.initState();
    loadCurrentOrders();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();
    _animation = Tween<double>(begin: -1.0, end: 2.0).animate(_controller);

    Provider.of<RestaurantProvider>(context, listen: false).fetchRestaurants();
    _searchFoodAndRestaurants(query);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    Navigator.pop(context);
    // switch (index) {
    //   case 1:
    //     Navigator.pushNamed(context, AppRoutes.profilscreen);
    //     break;
    // }
  }

  //FUNCs
  Future<void> _searchFoodAndRestaurants(String query) async {
    try {
      final foodResults = await _apiService.getAllFood(); // Fetch all food
      //final storeResults = await _apiService.getAllStore(); // Fetch all food
      final restaurantResults =
          await _apiService.getListOfRestaurants(); // Fetch all restaurants

      // Filter food results
      final filteredFood = foodResults
          .where((food) =>
              food.libelle.toLowerCase().contains(query.toLowerCase()))
          .toList();
      //Filter restaurant results
      final filteredRestaurants = restaurantResults
          .where((restaurant) => restaurant.nomEtablissement
              .toLowerCase()
              .contains(query.toLowerCase()))
          .toList();

      setState(() {
        _foodResults = filteredFood;
        _restaurantResults = filteredRestaurants;
      });
    } catch (e) {
      debugPrint('Error searching: $e');
      // Handle the error, e.g., show an error message to the user
    }
  }

  //
  @override
  Widget build(BuildContext context) {
    _allItems.shuffle(); // Mélanger les éléments de _allItems

    return Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              CustomPaint(
                size: Size(
                  double.infinity,
                  MediaQuery.of(context).size.height * 0.6,
                ), // Largeur et hauteur du canvas
                painter: HalfCircleGradientPainter(),
              ),
              SingleChildScrollView(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        // child: AbsorbPointer(
                        child: buildSearchField(
                          isOutlined: false,
                          hintText: "Cherchez un restaurant ou une boutique",
                          onChanged: (String value) {
                            setState(() {
                              isSearching = value.isNotEmpty;
                              //query = value;
                              _searchFoodAndRestaurants(value);
                            });
                          },
                        ),
                      ),
                      if (isSearching) ...[
                        const SizedBox(height: 10),
                        _buildResultsList(),
                      ] else ...[
                        const SizedBox(height: 10),
                        widget.isLoading
                            ? _buildCommandeEnCoursAvecShimmer()
                            : _buildCommandeAvecEffetMiroir(),
                        const SizedBox(height: 10),
                        _buildCategoryList(),
                        const SizedBox(height: 10),
                        _buildVendorList(),
                        const SizedBox(height: 10),
                        if (_showPromotionBanner) _buildPromotionBanner(),
                        const SizedBox(height: 10),
                        _buildProductGrid(),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  //
  Widget _buildResultsList() {
    // Si la liste des restaurants est vide, afficher un message.
    if (_restaurantResults.isEmpty &&
        _foodResults.isEmpty /* && _StoreResults.isEmpty */) {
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
        // Afficher les restaurants filtrés
        if (_restaurantResults.isNotEmpty)
          ..._restaurantResults.map((restaurant) => _buildResultItem(
                restaurantName: restaurant.nomEtablissement,
                image: getFilePathResto(restaurant.logoUrl ?? ''),
                logo: restaurant.logo,
                cookTime: '',
                price: 0,
                isDish: false,
                foodName: '',
                id: restaurant.id,
                arguments: {'restaurant': restaurant},
              )),

        // Afficher les plats filtrés
        if (_foodResults.isNotEmpty)
          ..._foodResults.map((food) => _buildResultItem(
                foodName: food.libelle,
                image: getFilePathResto(food.imageUrl ?? ''),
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
          } else {
            // Navigation vers le menu du restaurant
            Navigator.pushNamed(
              context,
              AppRoutes.restaurantsmenuscreen,
              arguments: {
                'restaurant': arguments
              }, // Passez le restaurant comme argument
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
                            logo ?? "assets/icons/icon768.png",
                          ),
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
                          style: AppTextStyles.body(size: "text6"),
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

  Widget _buildCategoryItemWithImage(
      String title, String imagePath, Function() onTap) {
    bool isShoppingCategory = title == "Shopping &\nmagasins";
    return InkWell(
      onTap: onTap,
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            width: MediaQuery.of(context).size.width * 0.27,
            height: MediaQuery.of(context).size.width * 0.3,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(imagePath,
                    width: MediaQuery.of(context).size.width * 0.12,
                    height: MediaQuery.of(context).size.width * 0.12,
                    fit: BoxFit.cover),
                const SizedBox(height: 8),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body(size: "text7"),
                ),
              ],
            ),
          ),
          isShoppingCategory
              ? Positioned(
                  top: 5,
                  right: 5,
                  child: ShaderMask(
                    shaderCallback: (Rect bounds) {
                      return AppColors.linearGradient.createShader(bounds);
                    },
                    child: const Icon(TablerIcons.star_filled,
                        color: Colors.red, size: 15),
                  ),
                )
              : Container(),
        ],
      ),
    );
  }

  Widget _buildVendorItem(String name, String logoPath) {
    return Stack(
      clipBehavior: Clip.none, // Permet à l'étoile de déborder du Stack
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: AppColors.linearGradient,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Container(
            margin: const EdgeInsets.all(1),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Image.network(
                  logoPath,
                  width: 21,
                  height: 21,
                  fit: BoxFit.cover,
                ),
                const SizedBox(width: 8),
                Text(name, style: AppTextStyles.body()),
              ],
            ),
          ),
        ),
        Positioned(
          top: -5,
          right: -5,
          child: ShaderMask(
            shaderCallback: (Rect bounds) {
              return AppColors.linearGradient.createShader(bounds);
            },
            child: const Icon(
              TablerIcons.star_filled,
              color: Colors.red,
              size: 15,
            ),
          ),
        ),
      ],
    );
  }

  /*Widget _buildProductGrid() {
    if (_allItems.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 100.0, bottom: 0.0), // Add top and bottom padding
        child:Center(child: Text('Aucune offre disponible.')));
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio:
            0.85, // Ajuster le ratio pour s'adapter à la nouvelle hauteur
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: _allItems.length,
      itemBuilder: (context, index) => _buildProductGridItem(_allItems[index]),
    );
  }
*/
  Widget _buildProductGrid() {
    if (_isLoading) {
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.85,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: 6, // Nombre d'éléments shimmer
        itemBuilder: (context, index) => _buildShimmerGridItem(),
      );
    }

    return FutureBuilder<List<DishModel>>(
      future: _apiService.getAllFood(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildShimmerGrid();
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              "Une erreur s'est produite lors du chargement des plats",
              style: AppTextStyles.body(color: AppColors.lightRed),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Text(
              "Aucun plat disponible",
              style: AppTextStyles.body(color: AppColors.mediumGrey),
            ),
          );
        }

        final dishes = snapshot.data!;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.85,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemCount: dishes.length,
          itemBuilder: (context, index) => _buildProductGridItem(dishes[index]),
        );
      },
    );
  }

  Widget _buildProductGridItem(DishModel dish) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          AppRoutes.fooddetailscreen,
          arguments: dish,
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.4),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 0),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(10)),
              child: Image.network(
                getFilePathResto(dish.imageUrl),
                width: double.infinity,
                height: MediaQuery.of(context).size.height * 0.15,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: double.infinity,
                    height: MediaQuery.of(context).size.height * 0.15,
                    color: Colors.grey[300],
                    child: const Icon(Icons.error),
                  );
                },
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Text(
                      dish.libelle,
                      style: AppTextStyles.body(size: "text7"),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    _buildItemInfo(TablerIcons.building_store,
                        dish.restaurant.nomEtablissement),
                    const SizedBox(height: 2),
                    _buildItemInfo(TablerIcons.clock, dish.cookTime),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemInfo(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon,
            size: 14,
            color: AppColors.mediumGrey), // Réduire la taille de l'icône
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.body(
                size: "text8",
                color: AppColors
                    .mediumGrey), // Utiliser une taille de texte plus petite
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildOfferItemWithImage(String title, String imagePath) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.blue[900],
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.local_offer, color: Colors.white),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          Image.asset(imagePath, width: 100, height: 100),
        ],
      ),
    );
  }

  Widget _buildPromotionBanner() {
    return Stack(
      children: [
        Container(
          height: MediaQuery.of(context).size.height * 0.18,
          decoration: BoxDecoration(
            image: const DecorationImage(
              image: AssetImage('assets/images/pub1.png'),
              fit: BoxFit.cover,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        Positioned(
          bottom: -3,
          left: 10,
          child: TextButton(
            onPressed: () {
              // Ajouter la logique pour ouvrir la section shopping

              SnackBarUtils.showCustomSnackBar(
                  context: context,
                  message: "Ce service sera disponible prochainement !");
            },
            child: Text('Bientôt',
                //'Ouvrir',
                style: AppTextStyles.body(
                    size: "text4", fontWeight: "bold", color: AppColors.white)),
          ),
        ),
        Positioned(
          top: 5,
          right: 5,
          child: GestureDetector(
            onTap: () {
              setState(() {
                _showPromotionBanner = false;
              });
            },
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.white.withOpacity(0.7),
                shape: BoxShape.circle,
              ),
              child: const Icon(TablerIcons.x, size: 20, color: Colors.black),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDrawerItem(int index, IconData icon, String title,
      {bool isLogout = false, bool isContact = false}) {
    bool isSelected = _selectedIndex == index;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: isSelected && !isLogout && !isContact
          ? const BoxDecoration(
              gradient: AppColors.linearGradient,
            )
          : null,
      child: ListTile(
        minTileHeight: 50,
        leading: isLogout
            ? ShaderMask(
                shaderCallback: (Rect bounds) {
                  return AppColors.linearGradient.createShader(bounds);
                },
                child: Icon(icon, color: Colors.white),
              )
            : Icon(icon, color: isSelected ? Colors.white : Colors.black),
        title: isLogout
            ? ShaderMask(
                shaderCallback: (Rect bounds) {
                  return AppColors.linearGradient.createShader(bounds);
                },
                child: Text(
                  title,
                  style: AppTextStyles.body(color: Colors.white),
                ),
              )
            : Text(
                title,
                style: AppTextStyles.body(
                    color: isSelected ? Colors.white : Colors.black),
              ),
        onTap: () {
          if (isLogout) {
            // Ajoutez ici la logique de déconnexion
            Navigator.of(context).pop();
          } else if (isContact) {
            // Ajoutez ici la logique pour "Nous contacter"
            Navigator.of(context).pop();
            // Vous pouvez ajouter d'autres actions ici, comme ouvrir une page de contact
          } else {
            _onItemTapped(index);
          }
        },
      ),
    );
  }

  Widget _buildCategoryList() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildCategoryItemWithImage(
            "Commander à\nmanger", "assets/images/burger.png", () {
          Navigator.pushNamed(context, AppRoutes.orderfoodscreen);
        }),
        _buildCategoryItemWithImage(
            "Demander un\ncoursier", "assets/images/box.png", () {
          Navigator.pushNamed(context, AppRoutes.courieraskingscreen);
        }),
        //"assets/images/robe.png"
        _buildCategoryItemWithImage(
            "Shopping &\nmagasins", "assets/images/dressblur.png", () {
          SnackBarUtils.showCustomSnackBar(
              context: context,
              message: "Ce service sera disponible prochainement !");
        }),
      ],
    );
  }

  Widget _buildVendorList() {
    final restaurantProvider = Provider.of<RestaurantProvider>(context);
    final restaurants = restaurantProvider.restaurants;
    // Waiting
    final lastTwoRestaurants = restaurants.sublist(
      max(0, restaurants.length - 2),
      restaurants.length,
    );

// Créer une liste de partenaires à partir des restaurants
    final List<Map<String, String?>> _partners =
        lastTwoRestaurants.map((restaurant) {
      return {
        "name": restaurant.nomEtablissement,
        "logo": restaurant.logo,
      };
    }).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 40,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _partners.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: _buildVendorItem(_partners[index]["name"]!,
                    getFilePathResto(_partners[index]["logo"]!)),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPubItem(Map<String, dynamic> item) {
    return Container(
      decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.4),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 0),
            ),
          ]),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(
              item["imagePath"],
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.4),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(10),
                  bottomRight: Radius.circular(10),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item["title"],
                    style: AppTextStyles.body(
                      size: "text6",
                      color: AppColors.white,
                      fontWeight: "bold",
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    "Des offres incroyables vous attendent dès aujourd'hui",
                    style: AppTextStyles.body(
                      size: "text7",
                      color: AppColors.white,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerGridItem() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 1,
              blurRadius: 2,
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              height: 120,
              color: Colors.white,
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 12,
                    width: double.infinity,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 10,
                    width: 100,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.85,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: 6,
      itemBuilder: (context, index) => _buildShimmerGridItem(),
    );
  }

  Widget _buildCommandeEnCoursAvecShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        // height: 63,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        margin: const EdgeInsets.symmetric(vertical: 5),
        decoration: BoxDecoration(
          color: Colors.grey.withOpacity(0.2),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: [
            Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: Colors.white, // Placeholder couleur
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Container(
                height: 16,
                color: Colors.white, // Placeholder pour le texte
              ),
            ),
            const SizedBox(width: 10),
            Container(
              height: 35,
              width: 80,
              color: Colors.white, // Placeholder pour le bouton
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommandeAvecEffetMiroir() {
    if (_currentOrders.isEmpty) {
      return const SizedBox.shrink();
    }

    return GestureDetector(
      onTap: () {
        if (_currentOrders.length == 1) {
          Navigator.pushNamed(context, AppRoutes.orderdonescreen, arguments: {
            'orderId': _currentOrders.first.id,
          });
        } else {
          _showOrdersBottomSheet();
        }
      },
      child: Stack(
        children: [
          Positioned.fill(
            child: Shimmer.fromColors(
              baseColor: Colors.white.withValues(alpha: 0.9),
              highlightColor: Colors.white,
              child: Container(
                width: 120,
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                Container(
                  height: 48,
                  width: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    image: const DecorationImage(
                      image: AssetImage('assets/images/burger.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Text(
                    _currentOrders.length == 1
                        ? "Commande #${_currentOrders.first.id}"
                        : "Vous avez ${_currentOrders.length} commandes",
                    style: AppTextStyles.body(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: PrimaryButton(
                    height: 35,
                    onPressed: () {
                      if (_currentOrders.length == 1) {
                        Navigator.pushNamed(context, AppRoutes.orderdonescreen,
                            arguments: {
                              'orderId': _currentOrders.first.id,
                            });
                      } else {
                        _showOrdersBottomSheet();
                      }
                    },
                    text: _currentOrders.length == 1 ? "Détails" : "Afficher",
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> loadCurrentOrders() async {
    if (!mounted) return;

    setState(() => _isLoadingOrders = true);
    try {
      final orders = await _apiService.getOrder();
      if (!mounted) return;

      setState(() {
        _currentOrders = orders;
        _isLoadingOrders = false;
      });
    } catch (e) {
      debugPrint('Erreur lors du chargement des commandes: $e');
      if (!mounted) return;

      setState(() {
        _isLoadingOrders = false;
      });
    }
  }

  void _showOrdersBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        height: MediaQuery.of(context).size.height * 0.8,
        width: MediaQuery.of(context).size.width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Vos commandes en cours",
              style: AppTextStyles.body(size: "text5", fontWeight: "bold"),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: _currentOrders.length,
                itemBuilder: (context, index) {
                  final order = _currentOrders[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        image: const DecorationImage(
                          image: AssetImage('assets/images/burger.png'),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    title: Text("Commande #${order.id}",
                        style: AppTextStyles.body(fontWeight: "bold")),
                    subtitle: Text(order.orderState.toString(),
                        style: AppTextStyles.body()),
                    trailing: GradientText(
                        "${order.totalAmount.toString()} F CFA",
                        style: AppTextStyles.body(
                            fontWeight: "bold", size: "text5")),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(
                        context,
                        AppRoutes.orderdonescreen,
                        arguments: {
                          'orderId': order.id,
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HalfCircleGradientPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // Appliquer le dégradé au Paint
    paint.shader = const LinearGradient(
      colors: [Color(0xFFFF0000), Color.fromARGB(255, 240, 4, 52)],
      begin: Alignment.topLeft,
      end: Alignment.centerRight,
    ).createShader(Rect.fromLTRB(0, 0, size.width, size.height));

    // Appliquer une rotation de 180 degrés (π radians)
    canvas.translate(
        size.width / 2, size.height / 2); // Déplacer l'origine au centre
    canvas.rotate(3.14159); // Rotation de 180 degrés
    canvas.translate(-size.width / 2, -size.height / 2); // Revenir à l'origine

    // Définir le chemin pour le demi-cercle vers le bas
    final path = Path()
      ..moveTo(0, size.height) // Départ en bas à gauche
      ..lineTo(size.width, size.height) // Ligne à droite
      ..lineTo(size.width, size.height / 2) // Ligne au milieu
      ..arcToPoint(
        Offset(0, size.height / 2), // Point de fin
        radius: Radius.circular(size.width), // Rayon du demi-cercle
        clockwise: false, // Direction du tracé vers le bas
      )
      ..close(); // Fermer le chemin

    canvas.drawPath(path, paint); // Dessiner le chemin avec le dégradé
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false; // Ne pas redessiner
  }
}
