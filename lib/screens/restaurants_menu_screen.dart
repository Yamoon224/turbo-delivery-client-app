import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:shimmer/shimmer.dart';
import 'package:provider/provider.dart';

import '../api/api_client.dart';
import '../models/dish_model.dart';
import '../models/dish_type_model.dart';
import '../models/restaurant_model.dart';
import '../routes/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../utils/get_file_path.dart';
import '../widgets/gradient_text.dart';
import '../services/api_service.dart';
import '../repositories/user_repository.dart';
import '../providers/cart_provider.dart';
import '../widgets/primary_button.dart';

class RestaurantsMenuScreen extends StatefulWidget {
  final RestaurantModel restaurant;
  const RestaurantsMenuScreen({super.key, required this.restaurant});

  @override
  State<RestaurantsMenuScreen> createState() => _RestaurantsMenuScreenState();
}

class _RestaurantsMenuScreenState extends State<RestaurantsMenuScreen>
    with TickerProviderStateMixin {
  List<DishTypeModel> foodTypes = [];
  List<DishTypeModel> availableFoodTypes = [];
  int _selectedIndex = 0;

  List<DishModel>? _dishes;
  List<DishModel>? _allDishes;
  final ApiService _apiService = ApiService(UserRepository(ApiClient()));

  late List<AnimationController> _controllers;
  late List<Animation<double>> _animations;
  late PageController _pageController;

  bool _isLoading = true;

  Future<void> getFoodType() async {
    try {
      final foodTypeApi = await _apiService.getFoodType();

      List<DishTypeModel> availableTypes = [];

      // Chercher et ajouter d'abord le type "TOUS"
      for (var type in foodTypeApi) {
        if (type.libelle.toUpperCase() == "TOUS") {
          availableTypes.add(type);
          break;
        }
      }

      // Ajouter les autres types qui ont des plats
      if (_allDishes != null) {
        for (var type in foodTypeApi) {
          if (type.libelle.toUpperCase() != "TOUS") {
            bool hasPlats = _allDishes!.any((dish) =>
                dish.dishType.libelle.toUpperCase() ==
                type.libelle.toUpperCase());
            if (hasPlats) {
              availableTypes.add(type);
            }
          }
        }
      }

      setState(() {
        foodTypes = foodTypeApi;
        availableFoodTypes = availableTypes;
        // Initialiser les plats avec tous les plats au démarrage
        _dishes = List.from(_allDishes ?? []);
      });
    } catch (e) {
      debugPrint('Erreur lors du chargement des types de plats: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCart();
    });
    _loadRestaurantDishes().then((_) {
      getFoodType();
    });
    print(widget.restaurant.nomEtablissement);
    _loadRestaurantDishes().then((_) {
      if (_dishes != null) {
        _controllers = List.generate(
          _dishes!.length,
          (index) => AnimationController(
            duration: const Duration(milliseconds: 300),
            vsync: this,
          ),
        );

        _animations = _controllers
            .map(
              (controller) => Tween<double>(begin: 0.0, end: 1.0).animate(
                CurvedAnimation(parent: controller, curve: Curves.easeOut),
              ),
            )
            .toList();

        // Démarrer les animations
        for (int i = 0; i < _controllers.length; i++) {
          Future.delayed(Duration(milliseconds: 100 * i), () {
            if (mounted) {
              _controllers[i].forward();
            }
          });
        }
      }
    });
  }

  Future<void> _loadRestaurantDishes() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final dishes =
          await _apiService.getFoodByRestaurant(widget.restaurant.id);

      if (mounted) {
        setState(() {
          _dishes = dishes;
          _allDishes = dishes;
          _isLoading = false;

          // Initialiser les animations après avoir chargé les plats
          _controllers = List.generate(
            dishes.length,
            (index) => AnimationController(
              duration: const Duration(milliseconds: 300),
              vsync: this,
            ),
          );

          _animations = _controllers
              .map(
                (controller) => Tween<double>(begin: 0.0, end: 1.0).animate(
                  CurvedAnimation(parent: controller, curve: Curves.easeOut),
                ),
              )
              .toList();

          // Démarrer les animations
          for (int i = 0; i < _controllers.length; i++) {
            Future.delayed(Duration(milliseconds: 100 * i), () {
              if (mounted) {
                _controllers[i].forward();
              }
            });
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
      debugPrint('Erreur lors de la récupération des plats : $e');
    }
  }

  Future<void> _loadCart() async {
    await Provider.of<CartProvider>(context, listen: false)
        .loadCartFromServer();
  }

  @override
  void dispose() {
    _pageController.dispose();
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Widget _buildShimmerEffect() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.95,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: 6,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        height: 12,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 80,
                        height: 12,
                        color: Colors.white,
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

  Widget _buildTabShimmerEffect() {
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 5,
        itemBuilder: (context, index) {
          return Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Column(
              children: [
                Container(
                  height: 60,
                  width: 60,
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 40,
                  height: 10,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: Text('Menu ${widget.restaurant.nomEtablissement}'),
            actions: [
              IconButton(
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.itemsearchscreen);
                },
                icon: const Icon(TablerIcons.search),
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: _isLoading
                    ? _buildTabShimmerEffect()
                    : SizedBox(
                        height: 100,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: availableFoodTypes.length,
                          itemBuilder: (context, index) {
                            final type = availableFoodTypes[index];
                            final imagePath =
                                getFilePathErp(type.pictureUrl ?? '');
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedIndex = index;
                                  _pageController.animateToPage(
                                    index,
                                    duration: const Duration(milliseconds: 300),
                                    curve: Curves.easeInOut,
                                  );
                                });
                              },
                              child: Column(
                                children: [
                                  Container(
                                    height: _selectedIndex == index ? 65 : 60,
                                    width: _selectedIndex == index ? 65 : 60,
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 5),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(15),
                                      gradient: _selectedIndex == index
                                          ? AppColors.linearGradient
                                          : null,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(2),
                                      child: Container(
                                        padding: const EdgeInsets.all(5),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(13),
                                        ),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(13),
                                            image: DecorationImage(
                                              image: NetworkImage(imagePath),
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  _selectedIndex != index
                                      ? Text(
                                          type.libelle.length > 5
                                              ? '${type.libelle.toLowerCase().substring(0, 5)}...'
                                              : type.libelle.toLowerCase(),
                                          style:
                                              AppTextStyles.body(size: "text7"),
                                        )
                                      : Container(
                                          margin: const EdgeInsets.only(top: 5),
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 5),
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(15),
                                            gradient: AppColors.linearGradient,
                                          ),
                                          child: Text(
                                            type.libelle.toLowerCase(),
                                            style: AppTextStyles.body(
                                              size: "text7",
                                              color: AppColors.white,
                                            ),
                                          ),
                                        ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
              ),
              // PageView pour les plats
              if (_dishes != null && _dishes!.isEmpty)
                const Expanded(
                  child: Center(
                    child: Text("Aucun plat disponible"),
                  ),
                )
              else
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() {
                        _selectedIndex = index;
                        if (_allDishes != null) {
                          if (availableFoodTypes[index].libelle.toUpperCase() ==
                              "TOUS") {
                            _dishes = List.from(_allDishes!);
                          } else {
                            _dishes = _allDishes!
                                .where((dish) =>
                                    dish.dishType.libelle.toUpperCase() ==
                                    availableFoodTypes[index]
                                        .libelle
                                        .toUpperCase())
                                .toList();
                          }
                        }
                      });
                    },
                    itemCount: _isLoading ? 5 : availableFoodTypes.length,
                    itemBuilder: (context, pageIndex) {
                      return SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Column(
                            children: [
                              if (_isLoading)
                                _buildShimmerEffect()
                              else if (_dishes == null || _dishes!.isEmpty)
                                SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.5,
                                  child: const Center(
                                    child: Text("Aucun plat disponible"),
                                  ),
                                )
                              else
                                GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    childAspectRatio: 0.95,
                                    crossAxisSpacing: 10,
                                    mainAxisSpacing: 10,
                                  ),
                                  itemCount: _dishes!.length,
                                  itemBuilder: (context, index) {
                                    final dish = _dishes![index];
                                    return ScaleTransition(
                                      scale: _animations[index],
                                      child: GestureDetector(
                                        onTap: () {
                                          Navigator.pushNamed(
                                            context,
                                            AppRoutes.fooddetailscreen,
                                            arguments: dish,
                                          );
                                        },
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(15),
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Stack(
                                                children: [
                                                  ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            15),
                                                    child: Image.network(
                                                      getFilePathResto(
                                                          dish.imageUrl),
                                                      fit: BoxFit.cover,
                                                      height:
                                                          MediaQuery.of(context)
                                                                  .size
                                                                  .height *
                                                              0.13,
                                                      width: double.infinity,
                                                      errorBuilder: (context,
                                                          error, stackTrace) {
                                                        return Container(
                                                          height: MediaQuery.of(
                                                                      context)
                                                                  .size
                                                                  .height *
                                                              0.13,
                                                          color:
                                                              Colors.grey[300],
                                                          child: const Icon(
                                                              Icons.error),
                                                        );
                                                      },
                                                    ),
                                                  ),
                                                  Positioned(
                                                    bottom: 5,
                                                    right: 10,
                                                    child: Container(
                                                      height: 24,
                                                      width: 40,
                                                      decoration: BoxDecoration(
                                                        gradient: AppColors
                                                            .linearGradient,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(10),
                                                      ),
                                                      child: const Center(
                                                        child: Icon(
                                                          TablerIcons
                                                              .shopping_cart,
                                                          color: Colors.white,
                                                          size: 20,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.all(8.0),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      dish.libelle,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: AppTextStyles.body(
                                                          size: 'text5',
                                                          fontWeight: "bold"),
                                                    ),
                                                    const SizedBox(height: 5),
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        GradientText(
                                                          '${dish.price} FCFA',
                                                          style: AppTextStyles
                                                              .body(),
                                                        ),
                                                        ShaderMask(
                                                          shaderCallback:
                                                              (bounds) => AppColors
                                                                  .linearGradient
                                                                  .createShader(
                                                                      bounds),
                                                          child: Row(
                                                            children: [
                                                              ShaderMask(
                                                                shaderCallback: (bounds) => AppColors
                                                                    .linearGradient
                                                                    .createShader(
                                                                        bounds),
                                                                child: const Icon(
                                                                    TablerIcons
                                                                        .clock,
                                                                    size: 16,
                                                                    color: AppColors
                                                                        .primaryRed),
                                                              ),
                                                              const SizedBox(
                                                                  width: 4),
                                                              GradientText(
                                                                dish.cookTime,
                                                                style:
                                                                    AppTextStyles
                                                                        .body(
                                                                  size: 'text7',
                                                                ),
                                                              ),
                                                            ],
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
                                      ),
                                    );
                                  },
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
}
