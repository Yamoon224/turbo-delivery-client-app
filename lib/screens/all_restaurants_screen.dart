import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:provider/provider.dart';

import '../api/api_client.dart';
import '../models/restaurant_model.dart';
import '../providers/favorite_provider.dart';
import '../repositories/user_repository.dart';
import '../routes/app_routes.dart';
import '../services/api_service.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../utils/get_file_path.dart';

class AllRestaurantsScreen extends StatefulWidget {
  const AllRestaurantsScreen({super.key});

  @override
  State<AllRestaurantsScreen> createState() => _AllRestaurantsScreenState();
}

class _AllRestaurantsScreenState extends State<AllRestaurantsScreen>
    with TickerProviderStateMixin {
  final apiService = ApiService(UserRepository(ApiClient()));
  List<RestaurantModel> restaurants = [];
  bool _isLoading = true;
  Map<String, bool> favorites = {};
  Map<String, AnimationController> _controllers = {};
  Map<String, Animation<double>> _scaleAnimations = {};
  Map<String, Animation<double>> _rotationAnimations = {};
  late AnimationController _controller;
  late Animation<double> _sizeAnimation;
  late Animation<Color?> _colorAnimation;
  late AnimationController _restaurantAnimationController;
  late List<Animation<double>> _restaurantScaleAnimations = [];
  late List<Animation<double>> _restaurantOpacityAnimations = [];

  @override
  void initState() {
    super.initState();

    _restaurantAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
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

      // Initialiser les contrôleurs après avoir récupéré les restaurants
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

      // Démarrer l'animation des restaurants
      _restaurantAnimationController.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _controllers.values.forEach((controller) => controller.dispose());
    _restaurantAnimationController.dispose();
    super.dispose();
  }

  Future<void> getListOfRestaurants() async {
    try {
      final restaurantsData = await apiService.getListOfRestaurants();
      setState(() {
        restaurants = restaurantsData;
        _isLoading = false;
      });
    } catch (error) {
      debugPrint("Erreur lors de la récupération des restaurants: $error");
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final favoriteState = Provider.of<FavoriteProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tous les Restaurants'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20.0),
              child: ListView.builder(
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
                          child: GestureDetector(
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.restaurantsmenuscreen,
                                arguments: {'restaurant': restaurant},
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
                                          logoPath,
                                          width: double.infinity,
                                          height: 150,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                            return Container(
                                              width: double.infinity,
                                              height: 150,
                                              color: Colors.grey[300],
                                              child: const Icon(Icons.error),
                                            );
                                          },
                                        ),
                                      ),
                                      Positioned(
                                        top: 10,
                                        right: 10,
                                        child: GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              final name =
                                                  restaurant.nomEtablissement;
                                              final id = restaurant.id;

                                              HapticFeedback.lightImpact();
                                              favoriteState.toggleFavorite(
                                                  restaurant.id);
                                              final isFavorite =
                                                  favorites[name] =
                                                      !(favorites[name] ??
                                                          false);

                                              if (_controllers
                                                      .containsKey(name) &&
                                                  _controllers[name] != null) {
                                                if (isFavorite) {
                                                  _controllers[name]!.forward();
                                                } else {
                                                  _controllers[name]!.reverse();
                                                }
                                              } else {
                                                print(
                                                    "Controller manquant pour : $name");
                                              }
                                            });
                                            _controllers[restaurant]?.reset();
                                            _controllers[restaurant]?.forward();
                                          },
                                          child: AnimatedBuilder(
                                            animation: _controllers[restaurant
                                                    .nomEtablissement] ??
                                                const AlwaysStoppedAnimation(0),
                                            builder: (context, child) {
                                              return Transform.scale(
                                                scale: _scaleAnimations[restaurant
                                                            .nomEtablissement]
                                                        ?.value ??
                                                    1.0,
                                                child: Transform.rotate(
                                                  angle: (_rotationAnimations[
                                                                  restaurant
                                                                      .nomEtablissement]
                                                              ?.value ??
                                                          0) *
                                                      3.14159,
                                                  child: Container(
                                                    padding:
                                                        const EdgeInsets.all(8),
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      color: AppColors.black
                                                          .withOpacity(0.5),
                                                    ),
                                                    child: Icon(
                                                      favoriteState.isFavorite(
                                                              restaurant.id)
                                                          ? TablerIcons
                                                              .heart_filled
                                                          : TablerIcons.heart,
                                                      color: favoriteState
                                                              .isFavorite(
                                                                  restaurant.id)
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        restaurant.nomEtablissement,
                                        style: AppTextStyles.body(
                                            size: "text5", fontWeight: "bold"),
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        restaurant.description ??
                                            'Aucune description',
                                        style: AppTextStyles.body(
                                            size: "text6", color: Colors.grey),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
    );
  }
}
