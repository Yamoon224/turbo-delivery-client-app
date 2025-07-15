import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:turbodeliveryclient/utils/snackbar_utils.dart';

import '../models/restaurant_model.dart';
import '../providers/favorite_provider.dart';
import '../repositories/user_repository.dart';
import '../routes/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../utils/get_file_path.dart';
import '../widgets/gradient_text.dart';
import '../widgets/primary_button.dart';
import 'package:turbodeliveryclient/api/api_client.dart';
import 'package:turbodeliveryclient/services/api_service.dart';
import 'package:turbodeliveryclient/models/restaurant_model.dart';

class FavorisScreen extends StatefulWidget {
  const FavorisScreen({super.key});

  @override
  State<FavorisScreen> createState() => _FavorisScreenState();
}

class _FavorisScreenState extends State<FavorisScreen>
    with TickerProviderStateMixin {
  final apiService = ApiService(UserRepository(ApiClient()));

  Set<int> selectedItems = {};
  bool isSelectionMode = false;

  List<RestaurantModel> favorites = [];

  Set<String> favoriteRestaurantIds = {};
  Future<void> _loadFavorites() async {
    try {
      final favoritesList = await apiService.getListUserFavapi();
      setState(() {
        favorites = [
          for (var fav in favoritesList)
            RestaurantModel(
                dateCreation: fav.dateCreation,
                dateEdition: fav.dateEdition,
                description: fav.description,
                email: fav.email,
                telephone: fav.telephone,
                codePostal: fav.codePostal,
                localisation: fav.localisation,
                dateService: fav.dateService,
                cni: fav.cni,
                pictures: fav.pictures,
                id: fav.id,
                logoUrl: fav.logoUrl,
                status: fav.status,
                deleted: fav.deleted,
                nomEtablissement: fav.nomEtablissement,
                openingHours: fav.openingHours,
                commune: fav.commune,
                isOpen: fav.isOpen,
                idLocation: fav.idLocation),
        ];

        // Initialize _animations here
        _animationController = AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 1000),
        );

        _animations = List.generate(
          favorites.length,
          (index) => Tween<double>(begin: 0.0, end: 1.0).animate(
            CurvedAnimation(
              parent: _animationController,
              curve: Interval(
                (index / favorites.length) * 0.5,
                ((index + 1) / favorites.length) * 0.5,
                curve: Curves.easeOut,
              ),
            ),
          ),
        );

        _animationController.forward(); // Start the animation
        // print("Favoris chargés : $favorites");
      });
    } catch (error) {
      // print("Error loading favorites: $error");
    }
  }

  bool isLoading = true;
  late AnimationController _animationController;
  late List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    _loadFavorites().then((_) {
      setState(() {
        _animationController = AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 1000),
        );

        _animations = List.generate(
          favorites.length,
          (index) => Tween<double>(begin: 0.0, end: 1.0).animate(
            CurvedAnimation(
              parent: _animationController,
              curve: Interval(
                (index / favorites.length) * 0.5,
                ((index + 1) / favorites.length) * 0.5,
                curve: Curves.easeOut,
              ),
            ),
          ),
        );

        _animationController.forward(); // Start the animation
      });
    });
    // Simuler un chargement
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
        _animationController.forward();
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GradientText(
                  'Mes favoris',
                  style: AppTextStyles.title(),
                ),
                if (isSelectionMode)
                  PrimaryButton(
                    height: 30,
                    fontSize: "text7",
                    text: 'Annuler',
                    onPressed: () {
                      setState(() {
                        isSelectionMode = false;
                        selectedItems.clear();
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: isLoading
                  ? _buildShimmerGrid()
                  : Visibility(
                      visible: favorites.isNotEmpty,
                      replacement: Center(
                        child: Text(
                          'Aucun favoris',
                          style:
                              AppTextStyles.body(color: AppColors.mediumGrey),
                        ),
                      ),
                      child: GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 1,
                          crossAxisSpacing: 30,
                          mainAxisSpacing: 0,
                        ),
                        itemCount: favorites.length,
                        itemBuilder: (context, index) {
                          return _buildFavoriteItem(index);
                        },
                      ),
                    ),
            )
          ],
        ),
        if (isSelectionMode)
          Positioned(
            bottom: 20,
            right: 0,
            left: 0,
            child: Container(
              height: 50,
              width: 100,
              color: Colors.transparent,
              child: PrimaryButton(
                text: 'Retirer des favoris',
                onPressed: () async {
                  final favoriteState =
                      Provider.of<FavoriteProvider>(context, listen: false);
                  try {
                    final favoryMIdsToDelete = selectedItems
                        .map((index) => favorites[index].id as String?)
                        .whereType<String>()
                        .toList();

                    for (final favoryMId in favoryMIdsToDelete) {
                      favoriteState.toggleFavorite(favoryMId);
                      //await apiService.deleteRestoreUserFav(favoryMId);
                    }
                    setState(() {
                      favorites.removeWhere((item) =>
                          selectedItems.contains(favorites.indexOf(item)));
                      isSelectionMode = false;
                      selectedItems.clear();
                    });

                    SnackBarUtils.showSuccess(
                        context: context,
                        message: 'Favoris retirés avec succès');
                  } catch (e) {
                    SnackBarUtils.showError(
                        context: context,
                        message: 'Erreur lors de la suppression des favoris');
                  }
                },
              ),
            ),
          )
      ],
    );
  }

  Widget _buildFavoriteItem(int index) {
    if (index >= favorites.length) {
      return Container();
    }

    final item = favorites[index];
    final image = getFilePathResto(item.logoUrl!);
    return AnimatedBuilder(
      animation: _animations[index],
      builder: (context, child) {
        return Transform.scale(
          scale: _animations[index].value,
          child: Opacity(
            opacity: _animations[index].value,
            child: child,
          ),
        );
      },
      child: GestureDetector(
        onLongPress: () {
          setState(() {
            if (!isSelectionMode) {
              isSelectionMode = true;
              selectedItems.add(index);
            }
          });
        },
        onTap: () {
          if (isSelectionMode) {
            setState(() {
              if (selectedItems.contains(index)) {
                selectedItems.remove(index);
              } else {
                selectedItems.add(index);
              }
              if (selectedItems.isEmpty) {
                isSelectionMode = false;
              }
            });
          } else {
            Navigator.pushNamed(
              context,
              AppRoutes.restaurantsmenuscreen,
              arguments: {'restaurant': favorites[index]},
            );
          }
        },
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          image: DecorationImage(
                            image: item.logoUrl != null &&
                                    item.logoUrl!
                                        .isNotEmpty // Check for null and empty string
                                ? NetworkImage(
                                    image) // Access logo_url directly
                                : const AssetImage(
                                    'assets/images/fav1.png'), // Default image if logo_url is null or empty
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      if (isSelectionMode)
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color: selectedItems.contains(index)
                                  ? AppColors.primaryRed
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.nomEtablissement,
                          style: AppTextStyles.body(fontWeight: "bold")),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          // Text(item['openingHours'] ?? 'no',
                          //     style: AppTextStyles.body(
                          //         size: "text7", color: AppColors.primaryRed)),
                          Container(
                            height: 2,
                            width: 2,
                            margin: const EdgeInsets.symmetric(horizontal: 5),
                            decoration: const BoxDecoration(
                              color: AppColors.lightGrey,
                              shape: BoxShape.circle,
                            ),
                          ),
                          Text(item.commune,
                              style: AppTextStyles.body(
                                  size: "text7", color: AppColors.mediumGrey)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (isSelectionMode)
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selectedItems.contains(index)
                        ? AppColors.primaryRed
                        : AppColors.white.withOpacity(0.5),
                    border: Border.all(color: AppColors.primaryRed),
                  ),
                  child: selectedItems.contains(index)
                      ? const Icon(
                          TablerIcons.check,
                          color: AppColors.white,
                          size: 16,
                        )
                      : null,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerGrid() {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1,
        crossAxisSpacing: 30,
        mainAxisSpacing: 10,
      ),
      itemCount: 6, // Nombre d'éléments de chargement à afficher
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey[200]!,
          highlightColor: Colors.grey[100]!,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                height: 16,
                color: Colors.white,
              ),
              const SizedBox(height: 5),
              Container(
                width: 100,
                height: 12,
                color: Colors.white,
              ),
            ],
          ),
        );
      },
    );
  }
}
