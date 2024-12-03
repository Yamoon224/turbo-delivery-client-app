import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import '../api/api_client.dart';
import '../models/dish_model.dart';
import '../models/restaurant_model.dart';
import '../routes/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../utils/get_file_path.dart';
import '../widgets/custom_loading_overlay.dart';
import '../widgets/gradient_text.dart';
import '../services/api_service.dart';
import '../repositories/user_repository.dart';

class RestaurantsMenuScreen extends StatefulWidget {
  final RestaurantModel restaurant;
  const RestaurantsMenuScreen({super.key, required this.restaurant});

  @override
  State<RestaurantsMenuScreen> createState() => _RestaurantsMenuScreenState();
}

class _RestaurantsMenuScreenState extends State<RestaurantsMenuScreen>
    with TickerProviderStateMixin {
  final List<Map<String, String>> foodTypes = [
    {"name": 'Burger', "image": 'assets/images/burger.png'},
    {"name": 'Desserts', "image": 'assets/images/dessert.png'},
    {"name": 'Poulet', "image": 'assets/images/poulet.png'},
    {"name": 'Boissons', "image": 'assets/images/boisson.png'},
    {"name": 'Pizza', "image": 'assets/images/pizza.png'},
    {"name": 'Crêpes', "image": 'assets/images/crepe.png'},
    {"name": 'Patisserie', "image": 'assets/images/patisserie.png'},
    {"name": 'Maraiche', "image": 'assets/images/maraiche.png'},
  ];
  int _selectedIndex = 0; // Nouvel attribut pour suivre l'élément sélectionné

  // final List<Map<String, dynamic>> desserts = [
  //   {
  //     "nom": "Crème brûlée",
  //     "prix": 3500,
  //     "image": "assets/images/dessert2.png",
  //     "temps": 15,
  //   },
  //   {
  //     "nom": "Mousse au chocolat",
  //     "prix": 3000,
  //     "image": "assets/images/dessert3.png",
  //     "temps": 10,
  //   },
  //   {
  //     "nom": "Tarte au citron meringuée",
  //     "prix": 4000,
  //     "image": "assets/images/dessert4.png",
  //     "temps": 20,
  //   },
  //   {
  //     "nom": "Profiteroles",
  //     "prix": 4500,
  //     "image": "assets/images/dessert5.png",
  //     "temps": 25,
  //   },
  //   {
  //     "nom": "Île flottante",
  //     "prix": 3200,
  //     "image": "assets/images/dessert6.png",
  //     "temps": 18,
  //   },
  //   {
  //     "nom": "Mille-feuille",
  //     "prix": 3800,
  //     "image": "assets/images/dessert7.png",
  //     "temps": 15,
  //   },
  // ];

  List<DishModel> _dishes = []; // Nouvelle propriété pour stocker les plats
  final ApiService _apiService = ApiService(UserRepository(ApiClient()));

  late List<AnimationController> _controllers;
  late List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    print(widget.restaurant.nomEtablissement);
    _loadRestaurantDishes().then((_) {
      _controllers = List.generate(
        _dishes.length,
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

  Future<void> _loadRestaurantDishes() async {
    try {
      final dishes =
          await _apiService.getFoodByRestaurant(widget.restaurant.id);
      setState(() {
        _dishes = dishes;
      });
    } catch (e) {
      debugPrint('Erreur lors de la récupération des plats : $e');
      // Gérer l'erreur (afficher un message à l'utilisateur par exemple)
    }
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Restaurants"),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.itemsearchscreen,
                  arguments: foodTypes[_selectedIndex]["name"]);
            },
            icon: const Icon(TablerIcons.search),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              SizedBox(
                height: 90, // Augmenté pour accommoder le texte
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  scrollDirection: Axis.horizontal,
                  itemCount: foodTypes.length,
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedIndex = index;
                        });
                      },
                      child: Column(
                        children: [
                          Container(
                            height: _selectedIndex == index ? 60 : 50,
                            width: _selectedIndex == index ? 60 : 50,
                            margin: const EdgeInsets.symmetric(horizontal: 5),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15),
                              gradient: _selectedIndex == index
                                  ? AppColors.linearGradient
                                  : null,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(
                                  2), // Épaisseur de la bordure
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white, // Couleur de fond
                                  borderRadius: BorderRadius.circular(
                                      13), // Légèrement plus petit
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(3),
                                  child: Image.asset(
                                    foodTypes[index]["image"]!,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          _selectedIndex != index
                              ? const SizedBox.shrink()
                              : Container(
                                  margin: const EdgeInsets.only(top: 5),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(15),
                                    gradient: AppColors.linearGradient,
                                  ),
                                  child: Center(
                                    child: Text(
                                      foodTypes[index]["name"]!,
                                      style: AppTextStyles.body(
                                        size: "text7",
                                        color: AppColors.white,
                                      ),
                                    ),
                                  ),
                                ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              if (_dishes.isEmpty)
                const Center(
                  child: CustomLoadingOverlay(),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.95,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: _dishes.length,
                  itemBuilder: (context, index) {
                    final dish = _dishes[index];
                    final imagePath = getFilePathResto(dish.imageUrl);
                    return ScaleTransition(
                      scale: _animations[index],
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(15),
                                  child:
                                      // Image.asset(
                                      //   'assets/images/dessert2.png',
                                      //   fit: BoxFit.cover,
                                      //   height: 120,
                                      //   width: double.infinity,
                                      // ),
                                      Image.network(
                                    imagePath,
                                    fit: BoxFit.cover,
                                    height: 120,
                                    width: double.infinity,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        height: 120,
                                        color: Colors.grey[300],
                                        child: const Icon(Icons.error),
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
                                      gradient: AppColors.linearGradient,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Center(
                                      child: Icon(
                                        TablerIcons.shopping_cart,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    dish.libelle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.body(
                                        size: 'text5', fontWeight: "bold"),
                                  ),
                                  const SizedBox(height: 5),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      GradientText(
                                        '${dish.price} FCFA',
                                        style: AppTextStyles.body(),
                                      ),
                                      ShaderMask(
                                        shaderCallback: (bounds) => AppColors
                                            .linearGradient
                                            .createShader(bounds),
                                        child: Row(
                                          children: [
                                            ShaderMask(
                                              shaderCallback: (bounds) =>
                                                  AppColors.linearGradient
                                                      .createShader(bounds),
                                              child: const Icon(
                                                  TablerIcons.clock,
                                                  size: 16,
                                                  color: AppColors.primaryRed),
                                            ),
                                            const SizedBox(width: 4),
                                            GradientText(
                                              '${dish.cookTime}min',
                                              style: AppTextStyles.body(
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
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
