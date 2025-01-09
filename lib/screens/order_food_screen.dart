import 'package:carousel_slider/carousel_options.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:turbodeliveryclient/api/api_client.dart';
import 'package:turbodeliveryclient/providers/user_provider.dart';
import 'package:turbodeliveryclient/repositories/user_repository.dart';
import 'package:turbodeliveryclient/services/api_service.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

import '../models/dish_model.dart';
import '../models/dish_type_model.dart';
import '../models/restaurant_model.dart';
import '../providers/favorite_provider.dart';
import '../routes/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../utils/get_file_path.dart';
import '../widgets/gradient_text.dart';
import '../widgets/search_text_field.dart';
import '../providers/cart_provider.dart';

class OrderFoodScreen extends StatefulWidget {
  const OrderFoodScreen({super.key});

  @override
  State<OrderFoodScreen> createState() => _OrderFoodScreenState();
}

class _OrderFoodScreenState extends State<OrderFoodScreen>
    with TickerProviderStateMixin {
  int currentIndex = 0;

  // Ajoutez ces nouvelles variables
  late AnimationController _controller;
  late Animation<double> _sizeAnimation;
  late Animation<Color?> _colorAnimation;
  Map<String, bool> favorites = {};
  Map<String, AnimationController> _controllers = {};
  Map<String, Animation<double>> _scaleAnimations = {};
  Map<String, Animation<double>> _rotationAnimations = {};
  bool _isLoading = true;

  final apiService = ApiService(UserRepository(ApiClient()));
  UserProvider? userProvider;
  String? userGender;
  String? userCurrentLocation;

  late List<AnimationController> _foodTypeAnimationControllers;
  late List<Animation<double>> _foodTypeAnimations;
  late AnimationController _foodTypeAnimationController;
  late AnimationController _restaurantAnimationController;
  late List<Animation<double>> _restaurantScaleAnimations;
  late List<Animation<double>> _restaurantOpacityAnimations;

  CartProvider? cartProvider;

  List<DishModel> _foodResults = [];
  List<RestaurantModel> _restaurantResults = [];

  String query = '';
  bool isSearching = false;

  //X.PUB
  List<String> images = [
    'assets/images/festinfamilliale.png',
    'assets/images/festinfamilliale.png',
    'assets/images/festinfamilliale.png',
    'assets/images/festinfamilliale.png',
  ];

  Future<void> fetchPosition() async {
    try {
      // Vérifier les permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            userCurrentLocation = "Accès à la localisation refusé";
          });
          return;
        }
      }

      // Obtenir la position actuelle
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      // Convertir les coordonnées en adresse
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        setState(() {
          userCurrentLocation =
              "${place.locality ?? ''}, ${place.subLocality ?? ''}".trim();
        });
      } else {
        setState(() {
          userCurrentLocation = "Localisation non trouvée";
        });
      }
    } catch (error) {
      debugPrint("Erreur lors de la récupération de la position: $error");
      setState(() {
        userCurrentLocation = "Selectionner un lieux sur la carte";
      });
    }
  }

  //C.RESTAURANTS

  // LISTES
  List<Map<String, dynamic>> filterResto = [];

  List<DishTypeModel> foodTypes = [];
  // final List<Map<String, String>> foodTypes = [
  //   {"name": 'Burger', "image": 'assets/images/burger.png'},
  //   {"name": 'Desserts', "image": 'assets/images/dessert.png'},
  //   {"name": 'Poulet', "image": 'assets/images/poulet.png'},
  //   {"name": 'Boissons', "image": 'assets/images/boisson.png'},
  //   {"name": 'Pizza', "image": 'assets/images/pizza.png'},
  //   {"name": 'Crêpes', "image": 'assets/images/crepe.png'},
  //   {"name": 'Patisserie', "image": 'assets/images/patisserie.png'},
  //   {"name": 'Maraiche', "image": 'assets/images/maraiche.png'},
  // ];

  List<RestaurantModel> restaurants = [];
  //List<Map<String, dynamic>> restaurants = [];
  /* List<Map<String, dynamic>> restaurants = [
    {
      "name": "Agha",
      "image": "assets/images/res1.png",
      "duration": "35 min",
      "rating": 4.8,
    },
    {
      "name": "Petit Café",
      "image": "assets/images/res2.png",
      "duration": "35 min",
      "rating": 4.8,
    },
    {
      "name": "Eric Kayser",
      "image": "assets/images/res3.png",
      "duration": "35 min",
      "rating": 4.8,
    },
    {
      "name": "Hamburger",
      "image": "assets/images/res4.png",
      "duration": "35 min",
      "rating": 4.8,
    },
  ];
*/

  //  FONCTION
  Future<void> _searchFoodAndRestaurants(String query) async {
    try {
      final foodResults = await apiService.getAllFood(); // Fetch all food
      //final storeResults = await _apiService.getAllStore(); // Fetch all food
      final restaurantResults =
          await apiService.getListOfRestaurants(); // Fetch all restaurants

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

  Future<void> getFoodType() async {
    final foodTypeApi = await apiService.getFoodType();
    setState(() {
      foodTypes = foodTypeApi;
    });
  }

  Future<void> getListOfRestaurants() async {
    try {
      final restaurantsData = await apiService.getListOfRestaurants();
      setState(() {
        restaurants = restaurantsData;
      });
    } catch (error) {
      debugPrint("Erreur lors de la récupération des restaurants: $error");
      if (mounted) {
        //Navigator.pushReplacementNamed(context, AppRoutes.signin);
      }
    }
  }

  Future<void> getCart() async {
    if (cartProvider == null) return;
    try {
      await apiService.getCart();
    } catch (e) {
      debugPrint('Erreur lors du chargement du panier: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _searchFoodAndRestaurants(query);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      cartProvider = Provider.of<CartProvider>(context, listen: false);
      getCart();
    });

    _restaurantScaleAnimations = [];
    _restaurantOpacityAnimations = [];

    getListOfRestaurants().then((_) {
      setState(() {
        _restaurantScaleAnimations = List.generate(
          restaurants.length,
          (index) => Tween<double>(begin: 0.8, end: 1.0).animate(
            CurvedAnimation(
              parent: _restaurantAnimationController,
              curve: Interval(
                (index / restaurants.length) * 0.5,
                ((index + 1) / restaurants.length) * 0.5,
                curve: Curves.easeOut,
              ),
            ),
          ),
        );

        _restaurantOpacityAnimations = List.generate(
          restaurants.length,
          (index) => Tween<double>(begin: 0.0, end: 1.0).animate(
            CurvedAnimation(
              parent: _restaurantAnimationController,
              curve: Interval(
                (index / restaurants.length) * 0.5,
                ((index + 1) / restaurants.length) * 0.5,
                curve: Curves.easeOut,
              ),
            ),
          ),
        );
      });
    });

    getFoodType();
    getListOfRestaurants();
    fetchPosition();
    Provider.of<FavoriteProvider>(context, listen: false)
        .loadFavorites(context);
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _sizeAnimation = Tween<double>(begin: 0, end: 30).animate(_controller);
    _colorAnimation = ColorTween(
      begin: AppColors.white,
      end: AppColors.primaryRed,
    ).animate(_controller);

    // Initialiser les favoris et les contrôleurs APRÈS avoir récupéré les restaurants
    getListOfRestaurants().then((_) {
      // Maintenant que restaurants est rempli, initialiser les contrôleurs
      for (var restaurant in restaurants) {
        String name = restaurant.nomEtablissement;
        favorites[name] = false;

        _controllers[name] = AnimationController(
          duration: const Duration(milliseconds: 500),
          vsync: this,
        );

        _scaleAnimations[name] = TweenSequence<double>([
          TweenSequenceItem(
            tween: Tween(begin: 1.0, end: 1.8),
            weight: 1.0,
          ),
          TweenSequenceItem(
            tween: Tween(begin: 1.8, end: 1.0),
            weight: 1.0,
          ),
        ]).animate(CurvedAnimation(
          parent: _controllers[name]!,
          curve: Curves.easeInOut,
        ));

        _rotationAnimations[name] = Tween<double>(
          begin: 0,
          end: 2,
        ).animate(CurvedAnimation(
          parent: _controllers[name]!,
          curve: Curves.easeInOut,
        ));
      }
    });

    _foodTypeAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    // Initialiser les animations après avoir chargé les données
    getFoodType().then((_) {
      if (mounted) {
        setState(() {
          _foodTypeAnimationControllers = List.generate(
            foodTypes.length,
            (index) => AnimationController(
              duration: const Duration(milliseconds: 300),
              vsync: this,
            ),
          );

          _foodTypeAnimations = List.generate(
            foodTypes.length,
            (index) => Tween<double>(begin: 0.0, end: 1.0).animate(
              CurvedAnimation(
                parent: _foodTypeAnimationController,
                curve: Interval(
                  (index / foodTypes.length) * 0.5,
                  ((index + 1) / foodTypes.length) * 0.5,
                  curve: Curves.easeOut,
                ),
              ),
            ),
          );
        });

        // Démarrer l'animation après un court délai
        Future.delayed(Duration(milliseconds: 100), () {
          _foodTypeAnimationController.forward();
        });
      }
    });

    // Initialiser l'animation des restaurants
    _restaurantAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    // Simuler un chargement
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        _foodTypeAnimationController.forward();
        _restaurantAnimationController.forward(); // Ajoutez cette ligne
      }
    });

    // Initialiser la variable late dans le initState
    _foodTypeAnimations = List.generate(
      // Remplacer X par le nombre d'éléments dans votre liste de types d'aliments
      foodTypes.length,
      (index) => Tween<double>(
        begin: 0.0,
        end: 1.0,
      ).animate(
        CurvedAnimation(
          parent: AnimationController(
            vsync: this,
            duration: Duration(milliseconds: 200 + (index * 100)),
          )..forward(),
          curve: Curves.easeOut,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _foodTypeAnimationController.dispose();
    for (var controller in _foodTypeAnimationControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    userProvider = Provider.of<UserProvider>(context, listen: true);
    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onTap: () async {
            var result =
                await Navigator.pushNamed(context, AppRoutes.findlocationscreen)
                    as Map;

            setState(() {
              userCurrentLocation = result['description'];
            });
          },
          child: SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                //"Bonjour, ${userName ?? "Chargement..."}",
                Text(
                    'Bonjour, ${userProvider?.user?.gender == "HOMME" ? 'Mr' : 'Mme'} ${userProvider?.user?.prenoms ?? 'Chargement...'}',
                    style: AppTextStyles.body(size: "text4")),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(TablerIcons.map_pin_filled,
                        color: Colors.black, size: 16),
                    const SizedBox(width: 4),
                    Expanded(
                      child: DefaultTextStyle(
                        style: AppTextStyles.body(size: "text5"),
                        child: Text(
                          '${userCurrentLocation ?? 'Localisation...'} ',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const Icon(TablerIcons.chevron_down,
                        color: Colors.black, size: 16),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          IconButton(
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.cartscreen);
              },
              icon: Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(5.0),
                    child: ShaderMask(
                      shaderCallback: (bounds) =>
                          AppColors.linearGradient.createShader(bounds),
                      child: const Icon(TablerIcons.shopping_cart_plus,
                          color: AppColors.primaryRed),
                    ),
                  ),
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      margin: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        gradient: AppColors.linearGradient,
                        shape: BoxShape.circle,
                      ),
                      child: Consumer<CartProvider>(
                        builder: (context, cart, child) {
                          return Text(
                            cart.itemCount.toString(),
                            style: AppTextStyles.body(
                              size: 'text8',
                              color: Colors.white,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              )),
          const SizedBox(width: 10),
          // Builder(
          //   builder: (BuildContext context) {
          //     return GestureDetector(
          //       onTap: () {
          //         Scaffold.of(context).openDrawer();
          //       },
          //       child: const Padding(
          //         padding: EdgeInsets.only(right: 15),
          //         child: CircleAvatar(
          //           backgroundImage: AssetImage('assets/images/profil.jpeg'),
          //         ),
          //       ),
          //     );
          //   },
          // ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              child: _isLoading ? _buildLoadingContent() : _buildContent(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildShimmerSearchBar(),
        const SizedBox(height: 20),
        _buildShimmerText(),
        const SizedBox(height: 10),
        _buildShimmerGrid(),
        const SizedBox(height: 20),
        _buildShimmerCarousel(),
        const SizedBox(height: 20),
        _buildShimmerRestaurantsList(),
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
        // if (_restaurantResults.isNotEmpty)
        //   ..._restaurantResults.map((restaurant) => _buildResultItem(
        //         restaurantName: restaurant.nomEtablissement,
        //         image: getFilePathResto(restaurant.logoUrl ?? ''),
        //         logo: restaurant.logo,
        //         cookTime: '',
        //         price: 0,
        //         isDish: false,
        //         foodName: '',
        //         id: restaurant.id,
        //         arguments: {'restaurant': restaurant},
        //       )),

        // Afficher les plats filtrés
        if (_foodResults.isNotEmpty)
          ..._foodResults.map((food) {
            return _buildResultItem(
              foodName: food.libelle,
              image: getFilePathResto(food.imageUrl),
              logo: getFilePathResto(food.restaurant.logoUrl ?? ''),
              cookTime: food.cookTime,
              price: food.price,
              restaurantName: food.restaurant.nomEtablissement,
              isDish: true,
              id: '',
              arguments: food,
            );
          }),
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
                    child: image != null
                        ? Image.network(
                            //fait
                            image,
                            width: double.infinity,
                            height: MediaQuery.of(context).size.height * 0.2,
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
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          foodName,
                          style: AppTextStyles.body(size: "text6"),
                        ),
                        Row(
                          children: [
                            const Icon(TablerIcons.clock,
                                size: 15, color: Colors.grey),
                            const SizedBox(height: 5),
                            Text(
                              ' $cookTime',
                              style: AppTextStyles.body(color: Colors.grey),
                            ),
                          ],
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

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: GestureDetector(
            onTap: () {
              Navigator.pushNamed(
                context,
                AppRoutes.itemsearchscreen,
                //arguments: restaurants,);
                arguments: {
                  //'foodType': foodTypes,
                  'restaurants': restaurants,
                },
              );
            },
            child: Row(
              children: [
                Expanded(
                    //child: AbsorbPointer(
                    child: buildSearchField(
                        hintText: "Trouver un restaurant ou un plat",
                        onChanged: (String value) {
                          setState(() {
                            isSearching = value.isNotEmpty;
                            query = value;
                            _searchFoodAndRestaurants(value);
                          });
                        })),
                //),

                const SizedBox(width: 10),
                const Icon(TablerIcons.adjustments_horizontal, size: 30),
              ],
            ),
          ),
        ),
        if (!isSearching) ...[
          const SizedBox(height: 10),
          const SizedBox(height: 10),
          GradientText('Type de plats',
              style: AppTextStyles.body(size: "text4", fontWeight: "bold")),
          const SizedBox(height: 10),

          // Premier ListView pour la première moitié
          if (foodTypes.isNotEmpty)
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: (foodTypes.length / 2).ceil(),
                itemBuilder: (context, index) {
                  final imagePath = foodTypes[index].pictureUrl != null
                      ? getFilePathErp(foodTypes[index].pictureUrl ?? '')
                      : '';

                  return Padding(
                    padding: const EdgeInsets.only(right: 15),
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(context, AppRoutes.itemsearchscreen,
                            arguments: {
                              'foodType': foodTypes[index].libelle,
                              'restaurants': restaurants,
                            });
                      },
                      child: _buildFoodTypeItem(
                        foodTypes[index].libelle.toUpperCase(),
                        imagePath,
                        index,
                      ),
                    ),
                  );
                },
              ),
            ),

          // Deuxième ListView pour la seconde moitié
          if (foodTypes.isNotEmpty)
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: (foodTypes.length / 2).floor(),
                itemBuilder: (context, index) {
                  final actualIndex = index + (foodTypes.length / 2).ceil();
                  final imagePath = foodTypes[actualIndex].pictureUrl != null
                      ? getFilePathErp(foodTypes[actualIndex].pictureUrl ?? '')
                      : '';

                  return Padding(
                    padding: const EdgeInsets.only(right: 15),
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(context, AppRoutes.itemsearchscreen,
                            arguments: {
                              'foodType':
                                  foodTypes[actualIndex].libelle.toLowerCase(),
                              'restaurants': restaurants,
                            });
                      },
                      child: _buildFoodTypeItem(
                        foodTypes[actualIndex].libelle.toUpperCase(),
                        imagePath,
                        actualIndex,
                      ),
                    ),
                  );
                },
              ),
            ),

          CarouselSlider(
            options: CarouselOptions(
              aspectRatio: 18 / 9,
              viewportFraction: 1,
              enlargeCenterPage: true,
              enableInfiniteScroll: true,
              autoPlay: true,
              autoPlayInterval: const Duration(seconds: 3),
              autoPlayAnimationDuration: const Duration(milliseconds: 800),
              autoPlayCurve: Curves.fastOutSlowIn,
              onPageChanged: (index, reason) {
                setState(() {
                  currentIndex = index;
                });
              },
            ),
            items: images.map((image) {
              return Builder(
                builder: (BuildContext context) {
                  return Container(
                    width: MediaQuery.of(context).size.width,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Image.asset(
                        image,
                        fit: BoxFit.contain,
                      ),
                    ),
                  );
                },
              );
            }).toList(),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: images.asMap().entries.map((entry) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: currentIndex == entry.key ? 10 : 5,
                height: 5,
                margin: const EdgeInsets.symmetric(horizontal: 2.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: currentIndex == entry.key
                      ? AppColors.primaryRed
                      : AppColors.lightGrey.withOpacity(0.8),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          _buildRestaurantsList(),
        ],
        _buildResultsList(),
      ],
    );
  }

  Widget _buildRestaurantsList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GradientText(
              'Restaurants',
              style: AppTextStyles.body(size: "text4", fontWeight: "bold"),
            ),
            GestureDetector(
              onTap: () {
                Navigator.pushNamed(context, AppRoutes.allrestaurantsscreen);
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: AppColors.lightGrey.withOpacity(0.3),
                ),
                child: Center(
                  child: Text(
                    'Voir tout',
                    style: AppTextStyles.body(size: "text7"),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (restaurants.isNotEmpty)
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: restaurants.length,
            itemBuilder: (context, index) {
              final restaurant = restaurants[index];
              final logoPath = getFilePathResto(
                  restaurant.logo ?? "assets/icons/icon768.png");

              return AnimatedBuilder(
                animation: _restaurantAnimationController,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _restaurantScaleAnimations.length > index
                        ? _restaurantScaleAnimations[index].value
                        : 1.0,
                    child: Opacity(
                      opacity: _restaurantOpacityAnimations.length > index
                          ? _restaurantOpacityAnimations[index].value
                          : 1.0,
                      child: child,
                    ),
                  );
                },
                child: _buildRestaurantItem(
                    name: restaurant.nomEtablissement,
                    image: logoPath,
                    id: restaurant.id,
                    isOpen: restaurant.isOpen),
              );
            },
          ),
      ],
    );
  }

  Widget _buildRestaurantItem(
      {required String name,
      required String image,
      required String id,
      required bool isOpen
      //required String duration,
      //required double rating,
      }) {
    final favoriteState = Provider.of<FavoriteProvider>(context);

    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          AppRoutes.restaurantsmenuscreen,
          arguments: {
            'restaurant':
                restaurants.firstWhere((restaurant) => restaurant.id == id),
          },
        );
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
                    image,
                    width: double.infinity,
                    height: MediaQuery.of(context).size.height * 0.2,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: double.infinity,
                        height: 150,
                        color: Colors.grey[300],
                        child: const Icon(Icons.error),
                      );
                    },
                  ), //fait
                ),
                !isOpen
                    ? Positioned(
                        top: 10,
                        left: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                              color: AppColors.primaryRed,
                              borderRadius: BorderRadius.circular(15)),
                          child: Text(
                            "Fermé",
                            style: AppTextStyles.body(color: AppColors.white),
                          ),
                        ))
                    : const SizedBox.shrink(),
                Positioned(
                  top: 10,
                  right: 10,
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        HapticFeedback.lightImpact();
                        favoriteState.toggleFavorite(id);
                        final isFavorite =
                            favorites[name] = !(favorites[name] ?? false);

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
                      _controllers[name]?.reset();
                      _controllers[name]?.forward();
                    },
                    child: AnimatedBuilder(
                      animation:
                          _controllers[name] ?? AlwaysStoppedAnimation(0),
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _scaleAnimations[name]?.value ?? 1.0,
                          child: Transform.rotate(
                            angle: (_rotationAnimations[name]?.value ?? 0) *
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
                  name,
                  style: AppTextStyles.body(size: "text5", fontWeight: "bold"),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    /* Text(
                      duration + ' | ',
                      style: AppTextStyles.body(color: Colors.grey),
                    ),*/
                    // const Icon(Icons.star, color: Colors.amber, size: 16),
                    /*Text(
                      ' $rating',
                      style: AppTextStyles.body(color: Colors.grey),
                    ),*/
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFoodTypeItem(String title, String imagePath, int index) {
    if (_foodTypeAnimations.isEmpty || index >= _foodTypeAnimations.length) {
      return _buildFoodTypeItemWithoutAnimation(title, imagePath);
    }

    return AnimatedBuilder(
      animation: _foodTypeAnimations[index],
      builder: (context, child) {
        return Transform.scale(
          scale: _foodTypeAnimations[index].value,
          child: Opacity(
            opacity: _foodTypeAnimations[index].value,
            child: child,
          ),
        );
      },
      child: _buildFoodTypeItemWithoutAnimation(title, imagePath),
    );
  }

  Widget _buildFoodTypeItemWithoutAnimation(String title, String imagePath) {
    return Column(
      children: [
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: imagePath == ""
                  ? const AssetImage('assets/icons/icon768.png')
                  : NetworkImage(imagePath), //fait
              fit: BoxFit.cover,
            ),
            borderRadius: BorderRadius.circular(15),
            color: AppColors.lightGrey.withOpacity(0.3),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          title,
          style: AppTextStyles.body(size: "text7"),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildShimmerSearchBar() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
        ),
      ),
    );
  }

  Widget _buildShimmerText() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        width: 150,
        height: 20,
        color: Colors.white,
      ),
    );
  }

  Widget _buildShimmerGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 0.8),
      itemCount: 8,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Column(
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15)),
              ),
              const SizedBox(height: 5),
              Container(
                width: 40,
                height: 10,
                color: Colors.white,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildShimmerCarousel() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        width: double.infinity,
        height: MediaQuery.of(context).size.height * 0.2,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
      ),
    );
  }

  Widget _buildShimmerRestaurantsList() {
    return Column(
      children: List.generate(3, (index) => _buildShimmerRestaurantItem()),
    );
  }

  Widget _buildShimmerRestaurantItem() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 150,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: 150,
              height: 20,
              color: Colors.white,
            ),
            const SizedBox(height: 5),
            Container(
              width: 100,
              height: 15,
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}

// Ajoutez cette classe de peintre personnalisé en dehors de votre widget principal
class CloudPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primaryRed
      ..style = PaintingStyle.fill;

    final path = Path();

    // Point de départ
    path.moveTo(size.width * 0.2, size.height * 0.5);

    // Dessiner les cercles qui forment le nuage
    canvas.drawCircle(
      Offset(size.width * 0.3, size.height * 0.5),
      size.height * 0.6,
      paint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.4),
      size.height * 0.5,
      paint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.7, size.height * 0.5),
      size.height * 0.4,
      paint,
    );

    // Ajouter l'ombre
    final shadowPaint = Paint()
      ..color = Colors.grey.withOpacity(0.3)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3);

    canvas.drawPath(path, shadowPaint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
